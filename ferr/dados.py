# traduz as tabelas do jogo (dados.gd, anima.gd, cena.gd) para Lua, sem redigitar nada
import re
J='/home/claude/gatos/jogo/'
def bloco(s,ini):
    i=s.index(ini);i=s.index(':=',i)+2;d=0;j=i;a=False
    while True:
        c=s[j]
        if c=='"':a=not a
        elif not a:
            if c in '[{(':d+=1
            elif c in ']})':
                d-=1
                if d==0:return s[i:j+1]
        j+=1
def lua(t):
    o=[];pil=[];a=False;i=0
    while i<len(t):
        c=t[i]
        if c=='"':
            j=i+1
            while t[j]!='"':j+=1
            o.append(t[i:j+1]);i=j+1;continue
        if c=='[':o.append('{')
        elif c==']':o.append('}')
        elif c=='#':
            while t[i]!='\n':i+=1
            continue
        else:o.append(c)
        i+=1
    s=''.join(o);s=re.sub(r'(\d)\.(?!\d)',r'\1',s);s=re.sub(r'(?<![\d.])-?\.(?=\d)',lambda m:m[0].replace('.','0.'),s);return s
def ordem(t): # chaves do primeiro nivel, na ordem do arquivo
    d=0;a=False;r=[];i=0
    while i<len(t):
        c=t[i]
        if c=='"':a=not a
        elif not a:
            if c in '[{(':d+=1
            elif c in ']})':d-=1
            elif d==1:
                m=re.match(r'([a-z_0-9]+)=(?!=)',t[i:])
                if m and not re.match(r'[\w]',t[i-1]):r.append(m[1]);i+=len(m[0]);continue
        i+=1
    return r
s=['-- GERADO por ferr/dados.py a partir do codigo do jogo. Nao editar.\nlocal Vector3={new=function(x,y,z) return {x,y,z} end}\nlocal M={}\n'];da=open(J+'dados.gd').read()
for n in ('GATOS','SLOT','ROUPA','MON','BOSS','CORPO','GOLPES','FEIT','AD','SALA'):
    b=bloco(da,'const '+n+':');s.append('M.%s=%s\n'%(n,lua(b)))
    if b[0]=='{':s.append('M.ORD_%s={%s}\n'%(n,','.join('"%s"'%k for k in ordem(b))))
an=open(J+'anima.gd').read();s.append('M.ANIMA=%s\n'%lua(bloco(an,'const R:')))
ce=open(J+'cena.gd').read();s.append('M.TEMA=%s\nM.FIM=%s\nM.LUZ=%s\n'%(lua(bloco(ce,'const T:')),lua(bloco(ce,'const FIM:')),re.sub(r'Vector3\(',r'Vector3.new(',lua(bloco(ce,'const LUZ:')))))
jo=open(J+'jogo.gd').read();s.append('M.NOVO=%s\nM.CEN={cone={0,.27},aspirador={.10,.20},caixa={.03,-.18},agulha={-.02,.21}}\nreturn M\n'%lua(bloco(jo,'const NOVO:')))
open('/home/claude/gatos/roblox/src/Tabelas.luau','w').write(''.join(s))
