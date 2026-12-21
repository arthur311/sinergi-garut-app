"""Gabungkan gaya, data, aplikasi, dan foto menjadi satu berkas HTML.
Pakai: python3 bangun.py <folder repo web> <hasil.html>"""
import base64,io,sys,pathlib
from PIL import Image
S=pathlib.Path(__file__).parent; repo=pathlib.Path(sys.argv[1])/'public'
F={'papandayan':'gambar_wisata/1780713107_papandayan2.jpg','santolo':'gambar_wisata/1780713125_Pantai-Santolo-Garut.jpg','bagendit':'gambar_wisata/1780713203_bagendit2.jpg','cipanas':'gambar_penginapan/1780713325_hotelcipanas.jpg','darajat':'gambar_penginapan/1780713408_villadarajat.jpg'}
o=[]
for k,p in F.items():
    im=Image.open(repo/p).convert('RGB'); im=im.crop((0,int(im.height*.09),im.width,im.height)) if k=='papandayan' else im; im.thumbnail((900,900)); b=io.BytesIO(); im.save(b,'JPEG',quality=78,optimize=True,progressive=True)
    o.append(f'{k}:"data:image/jpeg;base64,{base64.b64encode(b.getvalue()).decode()}"'); print(k,im.size,len(b.getvalue())//1024,'KB')
r=lambda n:(S/n).read_text(encoding='utf8')
h=f'''<!DOCTYPE html>
<html lang="id"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>Sinergi Pariwisata Garut: Pratinjau Tahap 1</title>
<style>
{r('gaya.css')}</style></head>
<body><div id="app"><div id="demo"></div><div id="layar"></div><div id="lapis"></div><div id="toast" role="status" aria-live="polite"></div></div>
<script>
const FOTO={{{','.join(o)}}};
{r('data.js')}
{r('app.js')}</script></body></html>
'''
pathlib.Path(sys.argv[2]).write_text(h,encoding='utf8'); print('selesai',len(h)//1024,'KB')
