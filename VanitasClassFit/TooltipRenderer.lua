-- Native tooltip rendering: no detached windows, no custom anchoring or extra scoring.
local U=VCF_UI
local L=U.L
function U.Header(t,label)
 if not U.Get().modernTooltip then t:AddLine(' '); t:AddLine(label,.75,.85,1); return end
 local c=U.Theme().accent
 t:AddLine(' '); t:AddLine('|T'..U.media..'SectionMark:9:3:0:0|t  '..label,c[1],c[2],c[3])
end
function U.FitRow(t,label,score,token,r,g,b,own)
 local v=U.Get(); local n=math.floor(math.max(0,math.min(100,score))+.5)
 if not v.modernTooltip then t:AddDoubleLine(label,n..'/100',r,g,b,.85,.85,.85); return end
 local cr,cg,cb=U.ScoreColor(n)
 local right=(v.scoreBars and not own and (U.ScoreTexture(n,false)..'  ') or '')..n..'/100'
 t:AddDoubleLine(U.ClassIcon(token,14)..label,right,r,g,b,cr,cg,cb)
end
function U.OwnFit(t,label,score,token)
 local v=U.Get(); local n=math.floor(math.max(0,math.min(100,score))+.5)
 if not v.modernTooltip then t:AddDoubleLine(L('Deine Spezialisierung: ','Your specialization: ')..label,n..'/100',.8,.85,1,.85,.85,.85); return end
 U.Header(t,L('DEIN CLASS FIT','YOUR CLASS FIT'))
 local r,g,b=U.ScoreColor(n)
 local fit=n>=85 and L('Sehr hohe Eignung','Very high fit') or n>=70 and L('Hohe Eignung','High fit') or n>=40 and L('Mittlere Eignung','Moderate fit') or L('Geringe Eignung','Low fit')
 if v.scoreBars then t:AddDoubleLine(U.ScoreTexture(n,true)..'  '..n..'/100',fit,r,g,b,r,g,b) else t:AddDoubleLine(n..'/100',fit,r,g,b,r,g,b) end
 t:AddLine(U.ClassIcon(token,14)..label,.88,.88,.90)
end
function U.RenderTooltip(t,lines,detailed)
 local v=U.Get(); local c=U.Theme().accent
 t:AddLine(' ')
 t:AddLine('|T'..U.media..'Divider:2:180|t')
 if v.modernTooltip then t:AddLine('|T'..U.media..'MinimapIcon:18:18:0:0|t  VANITAS  /  CLASS FIT',c[1],c[2],c[3]) else t:AddLine('VanitasClassFit',.4,.8,1) end
 for _,line in ipairs(lines) do if line[1] then t:AddDoubleLine(unpack(line,2)) else t:AddLine(unpack(line,2)) end end
 if not detailed then t:AddLine(L('SHIFT  ·  Detaillierte Analyse','SHIFT  ·  Detailed analysis'),.64,.64,.69) end
 t:AddLine('|T'..U.media..'Divider:2:180|t'); t:AddLine(' ')
end
