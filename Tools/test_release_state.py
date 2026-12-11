import unittest
import tempfile
import pathlib
import zipfile
from release_state import plan, payload_hash, read_archive
from update_bis import lua


def fixture(version='0.6.1', date='2026-11-27', change=False, reverse=False, code=b'print(1)\n', doc=b'old'):
    rows = [{'id': i, 'name': 'Item '+str(i), 'stats': {'agi': 2 if not change or i != 1 else 3, 'sta': 1}, 'sources': [{'kind':'drop', 'text':'Boss "A"'}], 'slots':[1]} for i in range(1,1001)]
    if reverse:
        rows.reverse()
        rows = [dict(reversed(list(r.items()))) for r in rows]
    db = 'VCFBiSData = {date="'+date+'",sha256="'+'a'*64+'",count=1000,items={\n'+',\n'.join(map(lua,rows))+'\n}}\n'
    return {'Data/BiSData.lua':db.encode(), 'VanitasClassFit.toc':('## Version: '+version+'\n').encode(), 'VanitasClassFit.lua':code, 'README.md':doc}


class ReleaseTests(unittest.TestCase):
    def setUp(self):
        self.old = fixture()
        self.legacy = 'v0.6.1-db-aaaaaaaaaaaa-bbbbbbbb'
        self.new = 'v0.6.1-db.20261127.aaaaaaaaaa-bbbbbbbbbbbb'

    def test_noop_date_docs_and_order(self):
        self.assertEqual(plan(fixture(date='2026-11-28', reverse=True, doc=b'new'), self.old, self.new, True)['action'], 'skip')

    def test_legacy_adopt(self):
        x=plan(fixture(), self.old, self.legacy, False, 9848209)
        self.assertEqual((x['action'],x['existing_cf_id']),('adopt',9848209))
        self.assertEqual(plan(fixture(), self.old, self.legacy, True, 9848209)['action'],'adopt')
        self.assertEqual(plan(fixture(), self.old, self.legacy, False)['action'],'legacy_pending')

    def test_changed_data_keeps_software_version(self):
        x=plan(fixture(change=True),self.old,self.legacy,False,9848209,today='2026-11-28')
        self.assertEqual(x['action'],'new'); self.assertTrue(x['adoption_ignored']); self.assertEqual(x['software_version'],'0.6.1')
        self.assertTrue(x['release_id'].startswith('0.6.1-db.20261128.'))

    def test_code_only_keeps_db_date(self):
        x=plan(fixture(version='0.6.2',code=b'print(2)'), self.old,self.new,True,today='2026-11-29')
        self.assertEqual(x['database_date'],'2026-11-27'); self.assertFalse(x['database_changed'])
        self.assertTrue(x['release_id'].startswith('0.6.2-db.20261127.'))

    def test_code_without_manual_bump(self):
        with self.assertRaisesRegex(ValueError,'manually increase'):
            plan(fixture(code=b'print(2)'),self.old,self.new,True)

    def test_retry(self):
        self.assertEqual(plan(fixture(),self.old,self.new,False)['action'],'retry')

    def test_first_release_and_archive(self):
        self.assertEqual(plan(self.old,today='2026-11-27')['action'],'new')
        with tempfile.TemporaryDirectory() as d:
            p=pathlib.Path(d)/'test.zip'
            with zipfile.ZipFile(p,'w') as z:
                for name,data in self.old.items():z.writestr('VanitasClassFit/'+name,data)
            self.assertEqual(payload_hash(read_archive(p)),payload_hash(self.old))

    def test_downgrade_blocked(self):
        with self.assertRaisesRegex(ValueError,'lower software version'):
            plan(fixture(version='0.6.0'),self.old,self.new,True)

    def test_invalid_db(self):
        broken=dict(self.old); broken['Data/BiSData.lua']=b'VCFBiSData = {items={}}'
        with self.assertRaises(ValueError):plan(broken)

    def test_same_day_distinct_data(self):
        a=plan(self.old,today='2026-11-27'); b=plan(fixture(change=True),self.old,self.new,True,today='2026-11-27')
        self.assertNotEqual(a['tag'],b['tag'])

    def test_remove_bis(self):
        current=fixture(version='0.7.1'); del current['Data/BiSData.lua']
        x=plan(current,self.old,self.new,True)
        self.assertEqual((x['action'],x['release_id'],x['database_hash']),('new','0.7.1','none'))
        self.assertEqual(plan(current,current,'v0.7.1',True)['action'],'skip')
        self.assertEqual(plan(current,current,'v0.7.1',False)['action'],'retry')

    def test_no_db_requires_version_bump(self):
        current=fixture(); del current['Data/BiSData.lua']
        with self.assertRaisesRegex(ValueError,'manually increase'):
            plan(current,self.old,self.new,True)

    def test_prerelease_versions(self):
        old = fixture(version='2.0.0-alpha.1')
        new = fixture(version='2.0.0-alpha.2', code=b'print(2)')
        self.assertEqual(plan(new, old, 'v2.0.0-alpha.1', True)['software_version'], '2.0.0-alpha.2')
        with self.assertRaisesRegex(ValueError, 'lower software version'):
            plan(old, new, 'v2.0.0-alpha.2', True)
        stable = fixture(version='2.0.0', code=b'print(3)')
        self.assertEqual(plan(stable, new, 'v2.0.0-alpha.2', True)['software_version'], '2.0.0')


if __name__=='__main__':unittest.main()
