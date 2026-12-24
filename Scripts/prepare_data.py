#!/usr/bin/env python3
"""Prepare local Quran resources; do not commit the downloaded or generated texts."""
import argparse, hashlib, io, json, pathlib, subprocess, tempfile, urllib.request, zipfile
ROOT=pathlib.Path(__file__).resolve().parent.parent
URLS={
"arabic.txt":"https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=txt-2&agree=true",
"english.txt":"https://tanzil.net/trans/en.pickthall",
"urdu.txt":"https://tanzil.net/trans/ur.jalandhry",
"metadata.json":"https://api.alquran.cloud/v1/quran/quran-uthmani",
"clearquran.zip":"https://d.clearquran.com/text/clearquran-txt-allah-edition.zip",
}
def parse(data):
    pairs={}
    for line in data.decode('utf-8-sig').splitlines():
        if not line or not line[0].isdigit(): continue
        s,a,text=line.split('|',2)
        key=int(s),int(a)
        if key in pairs: raise ValueError(f"Duplicate verse: {key}")
        if not text: raise ValueError(f"Missing text: {key}")
        pairs[key]=text
    if len(pairs)!=6236: raise ValueError(f"Unexpected verse count: {len(pairs)}")
    return pairs
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--accept-terms',action='store_true',help='I have reviewed Tanzil Arabic text and translation terms for non-commercial use.')
    parser.add_argument('--source-dir',type=pathlib.Path,help='Use existing original downloads instead of the network.')
    parser.add_argument('--public-english',action='store_true',help='Prepare unchanged Arabic and ClearQuran English for the public beta; no Urdu.')
    args=parser.parse_args()
    if not args.accept_terms: parser.error('Review https://tanzil.net/docs/Text_License and https://tanzil.net/trans/ and then pass --accept-terms for non-commercial use.')
    def fetch(filename):
        if args.source_dir: return (args.source_dir/filename).read_bytes()
        if filename=='clearquran.zip':
            return subprocess.run(['/usr/bin/curl','-fLsS','--max-time','60',URLS[filename]],check=True,stdout=subprocess.PIPE).stdout
        with urllib.request.urlopen(URLS[filename],timeout=60) as response:
            return response.read(10_000_000)
    pinned=json.loads((ROOT/'Scripts/source-sha256.json').read_text())
    raw=[]
    for key in (['arabic'] if args.public_english else ['arabic','english','urdu']):
        data=fetch(key+'.txt')
        if hashlib.sha256(data).hexdigest()!=pinned[key]:
            raise ValueError(f'{key} source changed. Review the upstream edition and update its expected hash before building; no resources written.')
        raw.append(data)
    ar=parse(raw[0])
    english_notice=''
    if args.public_english:
        archive=fetch('clearquran.zip')
        if hashlib.sha256(archive).hexdigest()!=pinned['clearquran_archive']: raise ValueError('ClearQuran archive changed; review edition before building.')
        with zipfile.ZipFile(io.BytesIO(archive)) as z:
            clear=z.read('clearquran-allah-edition.txt')
            english_notice=z.read('_readme.txt').decode('utf-8-sig')
        if hashlib.sha256(clear).hexdigest()!=pinned['clearquran_english']: raise ValueError('ClearQuran text changed.')
        en=parse(clear); ur={}
        if ar.keys()!=en.keys(): raise ValueError('ClearQuran verse references differ from the Arabic text.')
    else:
        en,ur=map(parse,raw[1:])
        if not (ar.keys()==en.keys()==ur.keys()): raise ValueError('Verse references differ between editions.')
    metadata=json.loads(fetch('metadata.json'))['data']['surahs']
    if len(metadata)!=114 or [s['number'] for s in metadata]!=list(range(1,115)): raise ValueError('Invalid surah metadata.')
    rows=[]
    for s in metadata:
        n=s['number']; total=len(s['ayahs'])
        if sum(k[0]==n for k in ar)!=total: raise ValueError(f'Invalid chapter count: {n}')
        for a in range(1,total+1):
            k=n,a
            rows.append(dict(id=f'{n}:{a}',surah=s['englishName'],arabic=ar[k],english=en.get(k,''),urdu=ur.get(k,''),surahNumber=n,ayahNumber=a,surahArabic=s['name'],revelation=s['revelationType'],surahAyahs=total))
    if len(rows)!=6236: raise ValueError('Invalid total.')
    ids={v['id']:v for v in rows}
    refs=json.loads((ROOT/'Scripts/daily-references.json').read_text())
    if len(refs)!=len(set(refs)): raise ValueError('Repeated daily reference.')
    notice='\n'.join(l for l in raw[0].decode('utf-8-sig').splitlines() if l.startswith('#'))
    if english_notice: notice += '\n\nTranslation by Talal Itani, ClearQuran.com\n'+english_notice+'\nAdditional permissions: https://clearquran.com/download/ (wording unchanged, credit retained).'
    def write(path, verses):
        path.write_text(json.dumps({'notice':notice,'source':'https://tanzil.net','verses':verses},ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8')
    write(ROOT/'AyahApp/QuranLibrary.json',rows)
    write(ROOT/'Shared/Ayahs.json',[ids[ref] for ref in refs])
    print('Prepared 6,236 verses in 114 surahs with exact-text checks. Profile: '+('Public Arabic + ClearQuran English' if args.public_english else 'local Arabic/English/Urdu')+'.')
if __name__=='__main__':main()
