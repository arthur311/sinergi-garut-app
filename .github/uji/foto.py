"""Menguji pilih foto di APK sungguhan: masuk, pesan tiket, pilih foto dari galeri, kirim bukti, lalu buka PDF."""
import subprocess, re, time, sys, os, html
import xml.etree.ElementTree as ET
from PIL import Image
P='id.sinergigarut.sinergi_garut'; O='hasil-foto'; os.makedirs(O,exist_ok=True)
def adb(*a,b=False):
    r=subprocess.run(['adb',*a],capture_output=True); return r.stdout if b else r.stdout.decode(errors='replace')
def sh(c): return adb('shell',c)
def layar():
    for _ in range(6):
        sh('uiautomator dump /sdcard/u.xml'); x=adb('exec-out','cat','/sdcard/u.xml')
        try: return [(((n.get('text') or '')+'|'+(n.get('content-desc') or '')+'|'+(n.get('hint') or '')).strip('|'),n.get('resource-id'),n.get('class'),[int(v) for v in re.findall(r'\d+',n.get('bounds'))]) for n in ET.fromstring(x).iter('node')]
        except ET.ParseError: time.sleep(2)
    return []
def cari(pola,kelas=None):
    c=[n for n in layar() if (re.search(pola,n[0]) or re.search(pola,n[1] or '')) and (not kelas or kelas in n[2])]
    return min(c,key=lambda n:(n[3][2]-n[3][0])*(n[3][3]-n[3][1])) if c else None
L,T=map(int,re.findall(r'(\d+)x(\d+)',sh('wm size'))[-1])
def tap(pola,gulir=8,kelas=None,tunggu=2.0):
    for i in range(gulir+1):
        n=cari(pola,kelas)
        if n and n[3][3]-n[3][1]>20 and n[3][1]<T*.93:
            x0,y0,x1,y1=n[3]; sh(f'input tap {(x0+x1)//2} {(y0+y1)//2}'); time.sleep(tunggu); return True
        sh(f'input swipe {L//2} {int(T*.7)} {L//2} {int(T*.4)} 400'); time.sleep(1)
    return False
def foto(n): open(f'{O}/{n}.png','wb').write(adb('exec-out','screencap','-p',b=True))
def wajib(ok,n):
    if not ok: foto('gagal_'+n); print('LANGKAH GAGAL',n,[x[0] for x in layar() if x[0]][:40]); raise SystemExit(1)
N=Image.effect_noise
def gbr(m,u): i=N(u,60).convert('RGB'); return i if m=='RGB' else i.convert(m)
def tembus(): i=gbr('RGBA',(900,1600)); i.putalpha(N((900,1600),90)); return i
K={'jpg_biasa.jpg':lambda:gbr('RGB',(1080,1920)),'png_tangkapan_layar.png':None,'png_tembus.png':tembus,'png_palet.png':lambda:gbr('P',(800,1200)),'png_abu.png':lambda:gbr('L',(800,1200)),'png_16bit.png':lambda:gbr('L',(600,900)).convert('I').point(lambda v:v*256).convert('I;16'),'png_kecil.png':lambda:gbr('RGB',(120,200)),'png_besar.png':lambda:gbr('RGB',(3000,5000)),'png_panjang.png':lambda:gbr('RGB',(1080,9000)),'png.nama aneh (1).PNG':lambda:gbr('RGBA',(700,900))}
sh('settings put global window_animation_scale 0')
adb('install','-r',sys.argv[1]); sh(f'monkey -p {P} -c android.intent.category.LAUNCHER 1'); time.sleep(12)
wajib(tap('^Akun'),'akun'); wajib(tap('^Masuk'),'menu masuk'); wajib(tap('wisatawan@demo.com'),'pilih demo'); wajib(tap('^Masuk$',kelas='Button'),'masuk')
wajib(tap('^Pesanan'),'pesanan'); wajib(tap('^Bayar sekarang'),'bayar'); foto('00_bayar')
hasil=[]
for i,(n,f) in enumerate(K.items(),1):
    sh('rm -rf /sdcard/Pictures/uji; mkdir -p /sdcard/Pictures/uji')
    if f: f().save('/tmp/a.'+('jpg' if n.endswith('jpg') else 'png')); src='/tmp/a.'+('jpg' if n.endswith('jpg') else 'png')
    else: open('/tmp/a.png','wb').write(adb('exec-out','screencap','-p',b=True)); src='/tmp/a.png'
    adb('push',src,'/sdcard/Pictures/uji/'+n); sh('content call --uri content://media --method scan_volume --arg external_primary'); time.sleep(3)
    adb('logcat','-c'); ket=''
    if not tap('Pilih foto'): ket='tombol pilih foto tidak ada'
    else:
        time.sleep(3); foto(f'{i:02d}_galeri')
        if not tap(r'Photo taken|icon_thumbnail|Foto diambil',gulir=0): ket='foto tidak muncul di galeri: '+str([x[0] for x in layar() if x[0]][:15]); sh('input keyevent BACK'); time.sleep(2)
        else:
            time.sleep(4)
            if cari('Ganti foto') or tap('Ganti foto',gulir=0,tunggu=0): ket='DITERIMA'
            else:
                time.sleep(6); ket='DITERIMA (lambat)' if cari('Ganti foto') else 'TIDAK DITERIMA '+str([x[0] for x in layar() if 'bisa dibuka' in x[0]])
    foto(f'{i:02d}_hasil'); lg='\n'.join(x for x in adb('logcat','-d').splitlines() if re.search(r'ImageResizer|image_picker|FATAL|flutter|AndroidRuntime|FileUtils',x)); hasil.append((n,ket)); print(n,'->',ket); print(lg[-1200:])
    if 'DITERIMA' in ket and 'TIDAK' not in ket and n!=list(K)[-1]: tap('Ganti foto')
wajib(tap('^Kirim bukti'),'kirim'); foto('90_terkirim'); print('SETELAH KIRIM',[x[0] for x in layar() if 'Menunggu' in x[0]][:3])
wajib(tap('^E-tiket'),'e-tiket'); wajib(tap('^Simpan PDF'),'pdf'); time.sleep(6); foto('91_pdf'); print('PDF',[x[0] for x in layar() if x[0]][:12])
sh('input keyevent BACK'); time.sleep(2); wajib(tap('^Bagikan'),'bagikan'); time.sleep(4); foto('92_bagi'); print('BAGIKAN',[x[0] for x in layar() if x[0]][:12])
print('RINGKASAN'); [print(' ',a,'->',b) for a,b in hasil]
