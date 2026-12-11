#!/usr/bin/env python3
"""Compare generated VCF payloads, including legacy v0.6.1 archives."""
import argparse
import datetime as dt
import hashlib
import json
import pathlib
import re
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
DB = 'Data/BiSData.lua'
TOC = 'VanitasClassFit.toc'
VERSION = re.compile(r'^## Version:\s*(\d+\.\d+\.\d+(?:-(?:alpha|beta|rc)\.\d+)?)\s*$', re.M)
DATE = re.compile(r'\bdate="(\d{4}-\d{2}-\d{2})"')
HEX = re.compile(r'\bsha256="[a-f0-9]{64}"')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def canonical(obj):
    return json.dumps(obj, sort_keys=True, ensure_ascii=False, separators=(',', ':'), allow_nan=False).encode('utf-8')


class GeneratedLuaParser:
    """Parse only the literal subset emitted by update_bis.py; never execute Lua."""
    def __init__(self, source):
        self.s = source
        self.i = 0
        self.decoder = json.JSONDecoder(strict=False)

    def peek(self):
        while self.i < len(self.s) and self.s[self.i].isspace():
            self.i += 1
        return self.s[self.i:self.i+1]

    def eat(self, token):
        self.peek()
        if not self.s.startswith(token, self.i):
            raise ValueError(f'Expected {token!r} at {self.i}')
        self.i += len(token)

    def value(self):
        c = self.peek()
        if c == '"':
            value, self.i = self.decoder.raw_decode(self.s, self.i)
            return value
        if c == '{':
            self.eat('{')
            mapping = self.peek() == '['
            result = {} if mapping else []
            while self.peek() != '}':
                if mapping:
                    self.eat('['); key = self.value(); self.eat(']'); self.eat('=')
                    if not isinstance(key, str) or key in result:
                        raise ValueError('Invalid or duplicate generated Lua key')
                    result[key] = self.value()
                else:
                    result.append(self.value())
                if self.peek() == ',': self.eat(',')
                elif self.peek() != '}': raise ValueError('Missing table separator')
            self.eat('}')
            return result
        for token, value in [('true', True), ('false', False)]:
            if self.s.startswith(token, self.i):
                self.i += len(token)
                return value
        match = re.match(r'-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?', self.s[self.i:self.i+64])
        if not match:
            raise ValueError(f'Unexpected generated Lua value at {self.i}')
        token = match[0]; self.i += len(token)
        val = float(token) if any(x in token for x in '.eE') else int(token)
        return int(val) if isinstance(val, float) and val.is_integer() else val


def db_hash(data):
    source = data.decode('utf-8')
    start = re.search(r'\bitems=\{', source)
    if not start:
        raise ValueError('Missing generated item table')
    parser = GeneratedLuaParser(source[start.end()-1:])
    rows = parser.value()
    if not isinstance(rows, list) or len(rows) < 1000:
        raise ValueError('Database missing or incomplete')
    ids = [r['id'] for r in rows]
    if len(set(ids)) != len(ids):
        raise ValueError('Duplicate item ID')
    # Item and map-key order do not affect rankings. Source array order is preserved.
    return sha(canonical(sorted(rows, key=lambda row: row['id'])))


def normalize(name, data):
    if name.endswith(('.lua', '.toc', '.xml')):
        return data.replace(b'\r\n', b'\n')
    return data


def is_runtime(name):
    p = pathlib.PurePosixPath(name)
    return not (p.suffix.lower() in ('.md', '.txt') or p.name.lower().startswith(('readme', 'changelog', 'license', 'third_party')) or '__pycache__' in p.parts)


def payload_hash(files):
    database = db_hash(files[DB]) if DB in files else "none"
    runtime = {name: (database if name == DB else sha(normalize(name, data)))
               for name, data in files.items() if is_runtime(name)}
    return sha(canonical(runtime)), database


def software_hash(files):
    runtime = {name: sha(normalize(name, data)) for name, data in files.items()
               if name != DB and is_runtime(name)}
    return sha(canonical(runtime))


def get_version(files):
    match = VERSION.search(files[TOC].decode('utf-8'))
    if not match:
        raise ValueError('TOC version must be MAJOR.MINOR.PATCH with optional alpha/beta/rc suffix')
    return match[1]


def get_date(data):
    match = DATE.search(data.decode('utf-8'))
    if not match:
        raise ValueError('Missing DB date')
    return dt.date.fromisoformat(match[1]).isoformat()


def read_archive(path):
    with zipfile.ZipFile(path) as z:
        if z.testzip() is not None:
            raise ValueError('Invalid previous ZIP')
        prefix = 'VanitasClassFit/'
        files = {n[len(prefix):]: z.read(n) for n in z.namelist() if n.startswith(prefix) and not n.endswith('/')}
    if TOC not in files:
        raise ValueError('Previous release is not a complete VanitasClassFit ZIP')
    return files


def read_local(addon):
    return {p.relative_to(addon).as_posix(): p.read_bytes() for p in addon.rglob('*') if p.is_file()}


def version_key(version):
    core, sep, suffix = version.partition('-')
    major, minor, patch = map(int, core.split('.'))
    if not sep:
        return (major, minor, patch, 3, 0)
    stage, number = suffix.split('.')
    return (major, minor, patch, {'alpha': 0, 'beta': 1, 'rc': 2}[stage], int(number))


def plan(current, previous=None, previous_tag=None, uploaded=False, existing_cf_id=None, today=None):
    content, database = payload_hash(current)
    version = get_version(current)
    today = today or dt.datetime.now(dt.timezone.utc).date().isoformat()
    old_content, old_db, old_version = None, None, None
    if previous:
        old_content, old_db = payload_hash(previous)
        old_version = get_version(previous)
        if version_key(version) < version_key(old_version):
            raise ValueError('Refusing to publish a lower software version than the latest release')
    db_date = "none" if database == "none" else get_date(previous[DB]) if previous and old_db == database else today
    state = dict(software_version=version, database_date=db_date, database_hash=database,
                 content_hash=content, previous_tag=previous_tag,
                 database_changed=old_db != database, software_changed=not previous or software_hash(current) != software_hash(previous))
    if previous and (state['software_changed'] or (DB in current) != (DB in previous)) and old_version == version:
        raise ValueError('Runtime files changed: manually increase ## Version in VanitasClassFit.toc before publishing')
    # A legacy release has no semantic tag. The author can explicitly adopt its manually published file.
    legacy = bool(previous_tag and re.fullmatch(r'v\d+\.\d+\.\d+-db-[a-f0-9]+-[a-f0-9]+', previous_tag))
    if old_content == content:
        state.update(tag=previous_tag, action='skip' if uploaded else 'retry')
        if existing_cf_id and legacy:
            state.update(action='adopt', existing_cf_id=int(existing_cf_id))
        elif existing_cf_id and not uploaded:
            raise ValueError('Manual adoption is only supported for a matching legacy release')
        elif not uploaded and legacy:
            state.update(action='legacy_pending')
    else:
        release_id = version if database == 'none' else f'{version}-db.{db_date.replace("-", "")}.{database[:10]}-{content[:12]}'
        state.update(action='new', release_id=release_id, tag='v'+release_id)
        if existing_cf_id:
            state['adoption_ignored'] = True
    return state


def main():
    p = argparse.ArgumentParser()
    p.add_argument('--addon', type=pathlib.Path, default=ROOT/'VanitasClassFit')
    p.add_argument('--previous-zip', type=pathlib.Path)
    p.add_argument('--previous-tag')
    p.add_argument('--uploaded', action='store_true')
    p.add_argument('--existing-cf-id', type=int)
    p.add_argument('--output', type=pathlib.Path, required=True)
    a = p.parse_args()
    if bool(a.previous_zip) != bool(a.previous_tag): p.error('Previous ZIP and tag must be provided together')
    if a.existing_cf_id is not None and a.existing_cf_id <= 0: p.error('Invalid file ID')
    current = read_local(a.addon)
    previous = read_archive(a.previous_zip) if a.previous_zip else None
    state = plan(current, previous, a.previous_tag, a.uploaded, a.existing_cf_id)
    if state['action'] == 'new' and DB in current:
        # Keep DB date on code-only releases, and expose semantic hash instead of upstream raw JSON hash.
        path = a.addon/DB
        source = current[DB].decode('utf-8')
        source, n = DATE.subn('date="'+state['database_date']+'"', source, count=1)
        if n != 1: raise ValueError('DB date cannot be updated')
        source, n = HEX.subn('sha256="'+state['database_hash']+'"', source, count=1)
        if n != 1: raise ValueError('DB hash cannot be updated')
        path.write_text(source, encoding='utf-8')
    a.output.parent.mkdir(parents=True, exist_ok=True)
    a.output.write_text(json.dumps(state, indent=2)+'\n', encoding='utf-8')
    print(json.dumps(state, indent=2))

if __name__ == '__main__': main()
