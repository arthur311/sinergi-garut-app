"""Uji alur penuh pratinjau_app.html lewat ketukan seperti pengguna.
Pakai: python3 tests/uji.py pratinjau_app.html [folder gambar]   (butuh: pip install playwright pillow)"""
import sys,os,re,io,pathlib,datetime,traceback
from playwright.sync_api import sync_playwright
from PIL import Image
U=pathlib.Path(sys.argv[1]).resolve().as_uri(); G=sys.argv[2] if len(sys.argv)>2 else None
CH=next((p for p in ['/usr/bin/google-chrome','/usr/bin/chromium'] if os.path.exists(p)),None)
H=lambda n:(datetime.date.today()+datetime.timedelta(n)).isoformat()
b64=lambda w,h:(lambda b:(Image.effect_noise((w,h),90).convert('RGB').save(b,'JPEG',quality=95),b.getvalue())[1])(io.BytesIO())
hasil=[]
class P:
    def __init__(s,br,lebar=393,tinggi=851):
        s.c=br.new_context(viewport={'width':lebar,'height':tinggi},is_mobile=True,has_touch=True,device_scale_factor=1.5); s.p=s.c.new_page(); s.er=[]
        s.p.on('pageerror',lambda e:s.er.append(str(e))); s.p.on('console',lambda m:s.er.append(m.text) if m.type=='error' else 0); s.p.set_default_timeout(3000); s.p.goto(U)
    def a(s,act,x=None,n=0):
        s.p.locator(f'[data-a="{act}"]'+(f'[data-x="{x}"]' if x is not None else '')).nth(n).click()
    def isi(s,k,v): s.p.fill(f'#i-{k}',str(v))
    def t(s,sel='#layar'): return s.p.locator(sel).inner_text()
    def e(s,k): return s.p.locator(f'#e-{k}').inner_text().strip()
    def js(s,x,*v): return s.p.evaluate(x,*v)
    def peran(s,r):
        if s.p.locator('[data-a="peran"]').count()==0: s.a('demo'); s.a('gantiperan')
        s.a('peran',r)
    def tab(s,r): s.p.locator(f'.nav [data-x="{r}"]').click()
    def foto(s,n):
        if G: s.p.screenshot(path=f'{G}/{n}.png')
    def pesan(s,k,**f):
        s.tab('jelajah'); j=k.split(':')[0]; s.p.locator(f'.sg [data-x="jelajah:{j}"]').click(); s.a('lihat',k)
        for a,v in f.items(): s.isi(a,v)
        s.a('pesan',k)
U_=[]
def uji(n):
    def d(f): U_.append((n,f)); return f
    return d

for J,K,F,TOT,NM,TK in [('tiket','wisata:1',dict(tgl=H(10),jml=2),'Rp70.000','Gunung Papandayan','Tiket masuk'),('penginapan','penginapan:2',dict(tgl=H(10),co=H(13),jml=2),'Rp3.000.000','Villa Darajat Pass','Bukti booking penginapan'),('tour guide','guide:2',dict(tgl=H(10),jml=3),'Rp525.000','Dedi Suryana','Bukti booking tour guide')]:
    @uji(f'Alur penuh {J}: pesan, unggah foto, tolak, unggah ulang, konfirmasi, buka bukti')
    def _(p,K=K,F=F,TOT=TOT,NM=NM,TK=TK):
        p.peran('wisatawan'); p.pesan(K,**F); assert TOT in p.t(),p.t()
        p.a('kirim'); assert 'Pilih foto' in p.e('bukti')
        big=b64(2600,3000); assert len(big)>2e6; p.p.set_input_files('[data-file="bukti"]',{'name':'b.jpg','mimeType':'image/jpeg','buffer':big}); p.p.wait_for_selector('.pv')
        src=p.p.locator('.pv').get_attribute('src'); assert len(src)*.75<2e6
        p.a('kirim'); id=p.js('DB.pesanan[0].id'); k=f'[data-psn="{id}"]'; assert 'Menunggu Konfirmasi' in p.t(k)
        p.peran('admin'); p.tab('antrean'); p.p.locator(f'{k} [data-a="bukafoto"]').click(); assert p.p.locator('#bukti-penuh').get_attribute('src')==src; p.a('tutup')
        p.p.locator(f'{k} [data-a="tanyatolak"]').click(); p.a('tolak'); assert 'alasan' in p.e('als').lower(); p.isi('als','Foto buram'); p.a('tolak'); assert p.p.locator(k).count()==0
        p.peran('wisatawan'); p.tab('pesanan'); assert 'Belum Dibayar' in p.t(k) and 'Foto buram' in p.t(k)
        p.p.locator(f'{k} [data-a="ke"][data-x^="bayar"]').click(); assert 'Foto buram' in p.t(); p.a('struk'); p.a('kirim')
        p.peran('admin'); u=p.t('#n-uang'); n=int(p.t('#n-tunggu')); p.tab('antrean'); p.p.locator(f'{k} [data-a="lunas"]').click(); p.tab('ringkas'); assert p.t('#n-uang')!=u and int(p.t('#n-tunggu'))==n-1
        p.peran('wisatawan'); p.tab('pesanan'); p.p.locator(f'{k} [data-a="ke"][data-x^="tiket"]').click(); t=p.t(); assert TK in t and NM in t and TOT in t and 'Budi Santoso' in t; assert re.search(r'(ETK|HTL|GDE)-[A-Z0-9]{8}',t)
@uji('Semua bukti contoh lengkap, tanpa undefined / NaN / null')
def _(p):
    p.js("DB.pesanan.forEach(o=>{if(o.status==='tunggu')o.status='lunas'})")
    for u in (1,2):
        for i in p.js(f"DB.pesanan.filter(o=>o.uid==={u}).map(o=>o.id)"):
            for r in ('tiket','pesan','bayar'):
                t=p.js(f"(S.uid={u},S.tamu=false,ke('{r}',{i}),$('#layar').innerText)"); assert not re.search('undefined|NaN|null|Invalid',t),t
@uji('Tamu: Pesanan hanya ajakan masuk, dan setelah masuk kembali ke halaman semula')
def _(p):
    p.peran('tamu'); p.tab('pesanan'); assert 'Masuk untuk melihat pesanan' in p.t() and p.p.locator('[data-psn]').count()==0
    p.tab('jelajah'); p.a('lihat','wisata:2'); assert p.p.locator('[data-a="pesan"]').count()==0; p.a('masukdulu'); p.isi('em','wisatawan@demo.com'); p.isi('sd','salah'); p.a('masuk'); assert 'salah' in p.t('.kotak.r'); p.isi('sd','demo1234'); p.a('masuk'); assert 'Pantai Santolo' in p.t() and p.p.locator('[data-a="pesan"]').count()==1
@uji('Pesanan orang lain tidak bisa dibuka')
def _(p):
    p.peran('wisatawan'); i=p.js("DB.pesanan.find(o=>o.uid===2).id")
    for r in ('tiket','pesan','bayar'): p.js(f"ke('{r}',{i})"); assert 'Data tidak tersedia' in p.t()
    p.js(f"A.bukafoto({i})"); assert p.p.locator('#bukti-penuh').count()==0
@uji('Isian salah ditolak: 0, minus, desimal, huruf, lewat stok, tanggal lampau')
def _(p):
    p.peran('wisatawan'); n=p.js('DB.pesanan.length')
    for v in ('0','-5','1.5','abc','','101'):
        p.pesan('wisata:1',tgl=H(3),jml=v); assert p.e('jml'),v; p.p.locator('.nav').count() or p.a('mundur')
    p.pesan('wisata:1',tgl=H(-1),jml=1); assert 'lewat' in p.e('tgl'); p.a('mundur')
    for k in ('penginapan:1','guide:1'): p.pesan(k,tgl='2020-01-01'); assert 'lewat' in p.e('tgl'); p.a('mundur')
    p.pesan('penginapan:1',tgl=H(5),co=H(5)); assert 'setelah' in p.e('co'); p.a('mundur')
    p.pesan('penginapan:1',tgl=H(5),co=H(6),jml=99); assert '15 kamar' in p.e('jml'); p.a('mundur'); p.pesan('guide:2',tgl=H(5),jml=-2); assert p.e('jml'); assert p.js('DB.pesanan.length')==n
@uji('Total berubah saat jumlah atau tanggal diganti')
def _(p):
    p.peran('wisatawan'); p.tab('jelajah'); p.a('lihat','wisata:1'); p.isi('jml',4); assert 'Rp140.000' in p.t('#total'); p.a('tambah','jml'); assert 'Rp175.000' in p.t('#total'); p.a('kurang','jml'); p.a('kurang','jml'); assert 'Rp105.000' in p.t('#total'); p.a('mundur')
    p.p.locator('.sg [data-x="jelajah:penginapan"]').click(); p.a('lihat','penginapan:1'); p.isi('tgl',H(20)); p.isi('co',H(23)); p.isi('jml',2); assert 'Rp2.250.000' in p.t('#total')
@uji('Stok berkurang saat memesan dan kembali saat dibatalkan')
def _(p):
    s=lambda:p.js("cari('wisata',1).stok"); p.peran('wisatawan'); a=s(); p.pesan('wisata:1',tgl=H(3),jml=4); assert s()==a-4; p.a('tanyabatal'); p.a('batalkan'); assert s()==a; assert 'Dibatalkan' in p.t()
@uji('Lewat 24 jam: pesanan belum dibayar batal, yang menunggu konfirmasi tidak')
def _(p):
    p.peran('wisatawan'); a=p.js("cari('wisata',2).stok"); p.pesan('wisata:2',tgl=H(9),jml=3); p.a('mundur'); m=p.js("DB.pesanan.filter(o=>o.status==='tunggu').length"); p.a('demo'); p.a('majukan'); assert p.js("DB.pesanan.filter(o=>o.status==='belum').length")==0 and p.js("DB.pesanan.filter(o=>o.status==='tunggu').length")==m and p.js("cari('wisata',2).stok")==a
@uji('Kamar dihitung per malam; check-out boleh jadi check-in tamu lain')
def _(p):
    p.peran('wisatawan'); p.pesan('penginapan:2',tgl=H(30),co=H(32),jml=6); p.a('mundur'); p.pesan('penginapan:2',tgl=H(31),co=H(33),jml=3); assert '2 kamar' in p.e('jml'); p.isi('jml',2); p.a('pesan'); assert 'Pembayaran' in p.t(); p.a('mundur'); p.pesan('penginapan:2',tgl=H(33),co=H(34),jml=8); assert 'Pembayaran' in p.t()
@uji('Pemandu tidak bisa dobel di tanggal sama, bebas lagi setelah dibatalkan')
def _(p):
    p.peran('wisatawan'); p.pesan('guide:1',tgl=H(6)); assert 'sudah dipesan' in p.e('tgl'); p.a('mundur'); p.pesan('guide:2',tgl=H(8)); p.a('mundur'); p.pesan('guide:2',tgl=H(8)); assert 'sudah dipesan' in p.e('tgl'); p.a('mundur'); p.tab('pesanan'); i=p.js('DB.pesanan[0].id'); p.a('ke',f'bayar:{i}'); p.a('tanyabatal'); p.a('batalkan'); p.pesan('guide:2',tgl=H(8)); assert 'Pembayaran' in p.t()
for R,J,ISI,EX in [('pemilik_wisata','wisata',dict(nama='Curug Uji',lokasi='Cikajang',harga=12000,stok=30),'stok'),('pemilik_penginapan','penginapan',dict(nama='Losmen Uji',lokasi='Garut Kota',harga=90000,kamar=4,fas='WiFi'),'kamar'),('tour_guide','guide',dict(nama='Pemandu Uji',bahasa='Sunda',kontak='0811',harga=50000,alam='1 Tahun'),'bahasa')]:
    @uji(f'{R}: tambah, ubah, hapus langsung terlihat wisatawan; isian salah ditolak')
    def _(p,R=R,J=J,ISI=ISI,EX=EX):
        ada=lambda n:(p.peran('wisatawan'),p.tab('jelajah'),p.p.locator(f'.sg [data-x="jelajah:{J}"]').click(),n in p.t())[3]
        p.peran(R); p.a('ke','form:baru'); p.a('simpan'); assert p.e('nama') and p.e('harga') and p.e(EX)
        for k,v in ISI.items(): p.isi(k,v)
        for v in ('-5','0','1,5'): p.isi('harga',v); p.a('simpan'); assert p.e('harga'),v
        p.isi('harga',ISI['harga']); 
        if J!='guide': p.p.set_input_files('[data-file="foto"]',{'name':'a.jpg','mimeType':'image/jpeg','buffer':b64(300,200)}); p.p.wait_for_selector('.pv')
        p.a('simpan'); i=p.js(f'DB.{J}[0].id'); assert ada(ISI['nama'])
        p.peran(R); p.a('ke',f'form:{i}'); p.isi('harga',-1); p.a('simpan'); assert p.e('harga'); p.isi('harga',77000); p.isi('nama','Nama Baru'); p.a('simpan'); assert ada('Nama Baru') and 'Rp77.000' in p.t()
        p.peran(R); p.a('tanyahapus',i); p.a('tutup',n=0) if False else p.p.locator('.sh [data-a="tutup"]').click(); assert p.js(f'!!cari("{J}",{i})'); p.a('tanyahapus',i); p.a('hapus'); assert not ada('Nama Baru')
@uji('Pengelola hanya melihat data dan pesanan miliknya; data dengan pesanan aktif tidak bisa dihapus')
def _(p):
    p.peran('pemilik_wisata'); t=p.t(); assert 'Papandayan' in t and 'Bagendit' not in t; p.a('tanyahapus',1); assert p.p.locator('.ov').count()==0 and 'pesanan aktif' in p.t('#toast'); p.js("ke('form',3)"); assert 'Data tidak tersedia' in p.t(); p.js("ke('data',undefined,'akar')"); p.tab('masukan'); t=p.t(); assert 'Papandayan' in t and 'Hotel' not in t and 'Rina' not in t
    p.peran('tour_guide'); p.tab('masukan'); assert 'Belum ada pesanan' in p.t()
@uji('Penetapan pemilik memindahkan data ke pengelola')
def _(p):
    p.peran('admin'); p.tab('pengelola'); p.a('tab','pengelola:pemilik'); p.a('tetapkan','wisata:3'); assert p.e('pmwisata3'); p.p.select_option('#i-pmwisata3',label='Rudi Hermawan'); p.a('tetapkan','wisata:3'); assert 'Situ Bagendit' not in p.t(); p.peran('pemilik_wisata'); assert 'Situ Bagendit' in p.t()
@uji('Daftar pengelola: tertahan sampai disetujui; penolakan juga menutup akses; tidak ada pilihan admin')
def _(p):
    def login(e): p.isi('em',e); p.isi('sd','rahasia123' if 'baru' in e else 'demo1234'); p.a('masuk')
    p.peran('tamu'); p.tab('akun'); p.a('ke','daftar'); assert 'admin' not in p.js("[...document.querySelectorAll('#i-pr option')].map(o=>o.value)"); p.a('daftarkan'); assert all(p.e(k) for k in('nm','em','hp','sd'))
    p.isi('nm','Orang Baru'); p.isi('em','baru@x.id'); p.isi('hp','081200001111'); p.isi('sd','rahasia123'); p.p.select_option('#i-pr','pemilik_penginapan'); p.a('daftarkan'); assert 'disetujui admin' in p.t(); login('baru@x.id'); assert 'belum disetujui' in p.t('.kotak.r')
    p.peran('admin'); p.tab('pengelola'); p.a('setuju',p.js("DB.akun.find(a=>a.email==='baru@x.id').id")); p.a('tolakakun',8); p.tab('akun'); p.a('keluar'); login('maya@demo.com'); assert 'ditolak' in p.t('.kotak.r'); login('baru@x.id'); assert 'Penginapan saya' in p.t() and 'Belum ada data' in p.t()
@uji('Daftar wisatawan langsung masuk; email ganda ditolak')
def _(p):
    p.peran('tamu'); p.tab('akun'); p.a('ke','daftar'); p.isi('nm','Wati'); p.isi('em','SARI@demo.com'); p.isi('hp','081200001111'); p.isi('sd','rahasia123'); p.a('daftarkan'); assert 'terdaftar' in p.e('em'); p.isi('em','wati@x.id'); p.a('daftarkan'); assert 'Halo, Wati' in p.t(); p.tab('pesanan'); assert 'Belum ada pesanan' in p.t()
@uji('Keluar tersedia di lima peran; ubah kata sandi berfungsi')
def _(p):
    for r in ('wisatawan','pemilik_wisata','pemilik_penginapan','tour_guide','admin'): p.peran(r); p.tab('akun'); p.a('keluar'); assert p.js('S.uid')is None and 'Masuk' in p.t()
    p.peran('wisatawan'); p.tab('akun'); p.a('ke','sandi'); p.isi('s0','x'); p.isi('s1','abc'); p.isi('s2','d'); p.a('gantisandi'); assert p.e('s0') and p.e('s1') and p.e('s2'); p.isi('s0','demo1234'); p.isi('s1','sandibaru1'); p.isi('s2','sandibaru1'); p.a('gantisandi'); p.a('keluar'); p.isi('em','wisatawan@demo.com'); p.isi('sd','demo1234'); p.a('masuk'); assert 'salah' in p.t('.kotak.r'); p.isi('sd','sandibaru1'); p.a('masuk'); assert 'Halo, Budi' in p.t()
@uji('Pencarian: ketik huruf demi huruf, hasil bisa dibuka')
def _(p):
    p.peran('wisatawan'); p.a('ke','cari'); p.p.locator('#i-q').press_sequentially('santolo',delay=15); assert p.p.input_value('#i-q')=='santolo'; assert p.p.locator('.kt').count()==2; p.a('lihat','penginapan:3'); assert 'Santolo Beach Inn' in p.t('h1'); p.a('mundur'); p.isi('q','zzz'); assert 'Tidak ditemukan' in p.t()
@uji('Filter harga dan rekomendasi (anggaran, satu fasilitas, jumlah cocok)')
def _(p):
    p.peran('wisatawan'); p.tab('jelajah'); n=lambda:p.p.locator('.kt').count(); p.a('pilih','hg:murah'); assert n()==2; p.a('pilih','hg:sedang'); assert n()==1; p.a('pilih','hg:mahal'); assert n()==0
    p.a('tab','jelajah:penginapan'); p.a('ke','rekomendasi'); p.p.locator('#i-ag').press_sequentially('400000'); t=p.t(); assert '2 penginapan' in t and 'Villa' not in t and n()==2
    p.a('pilih','fs:wifi'); assert n()==1; p.a('pilih','fs:ac'); assert p.p.locator('.cp .on').count()==1 and 'Santolo' in p.t(); p.a('pilih','fs:kolam_renang'); assert n()==0; p.isi('ag',500000); assert 'Villa' in p.t() and 'Cipanas' not in p.t(); p.isi('ag','-1'); assert 'minimal 1' in p.t()
@uji('Keadaan memuat, kosong, gagal, offline di semua peran')
def _(p):
    for r in ('wisatawan','pemilik_wisata','admin'):
        p.peran(r); s=lambda x:(p.a('demo'),p.a('net',x)); s('memuat'); assert p.p.locator('.sk').count(); s('gagal'); p.a('net','normal'); assert not p.p.locator('.sk').count(); s('kosong'); assert 'Belum ada' in p.t() or 'sudah diperiksa' in p.t(); s('offline'); assert 'Tanpa internet' in p.t(); s('normal')
    p.peran('wisatawan'); p.a('demo'); p.a('net','offline'); n=p.js('DB.pesanan.length'); p.pesan('wisata:1',tgl=H(2)); assert p.js('DB.pesanan.length')==n and 'internet' in p.t('#toast')
@uji('Berkas bukan foto ditolak; teks berbahaya tidak dijalankan')
def _(p):
    p.peran('wisatawan'); p.pesan('guide:2',tgl=H(12),catatan='<img src=x onerror="window.KENA=1"><b>tes</b>'); p.p.set_input_files('[data-file="bukti"]',{'name':'a.jpg','mimeType':'image/jpeg','buffer':b'bukan foto'}); p.p.wait_for_selector('#e-bukti.pe'); p.a('struk'); p.a('kirim'); p.peran('tour_guide'); p.tab('masukan'); assert '<img src=x' in p.t() and not p.js('window.KENA')
ROUTE=[('wisatawan',['beranda','jelajah:wisata','jelajah:tiket','jelajah:penginapan','jelajah:guide','cari','detail:wisata:1','detail:penginapan:1','detail:guide:1','rekomendasi','pesanan','akun','sandi','login','daftar']),('pemilik_wisata',['data','form:baru','form:1','masukan']),('pemilik_penginapan',['data','form:baru','form:1','masukan']),('tour_guide',['data','form:baru','form:2','masukan']),('admin',['ringkas','antrean','pengelola:akun','pengelola:pemilik','akun'])]
def semua(p):
    for r,L in ROUTE:
        p.peran(r)
        X=L+([f'{a}:{i}' for i,s in p.js("DB.pesanan.filter(o=>o.uid===1).map(o=>[o.id,o.status])") for a in ('pesan','bayar','tiket')] if r=='wisatawan' else [])
        for x in X: p.js("x=>A.ke(x)",x); yield r,x
        p.a('demo'); yield r,'demo'; p.p.locator('.sh [data-a="tutup"]').last.click()
        if r=='admin': p.tab('antrean'); p.a('tanyatolak'); yield r,'tolak'; p.p.locator('.sh [data-a="tutup"]').click()
@uji('Bahasa Inggris: tidak ada sisa teks Indonesia di semua layar dan pesan galat')
def _(p):
    p.a('bahasa','en'); data=p.js("JSON.stringify([DB.wisata,DB.penginapan,DB.guide,DB.akun].flat().flatMap(x=>[x.nama,x.lokasi,x.ds,x.fas,x.bahasa,x.alam,x.email]).filter(Boolean).sort((a,b)=>b.length-a.length))"); import json; data=json.loads(data)
    KATA=r'\b(dan|yang|untuk|tidak|belum|sudah|anda|dengan|pesanan|pesan|bayar|pembayaran|masuk|keluar|daftar|lihat|semua|tiket|kamar|orang|malam|hari|tanggal|jumlah|harga|lokasi|menunggu|konfirmasi|lunas|dibatalkan|tolak|setujui|simpan|hapus|ubah|tambah|pilih|foto|wisata|penginapan|pemandu|pemilik|pengelola|akun|cari|beranda|jelajah|kembali|bukti|isi|minimal|wajib|data saya|bahasa|kata|sandi|stok|kode|lama|peran|tutup|waktu|ganti)\b'
    def cek(w):
        t=p.js("$('#app').innerText+' '+[...document.querySelectorAll('#app [placeholder],#app [aria-label],#app [alt]')].map(e=>(e.placeholder||'')+' '+(e.getAttribute('aria-label')||'')+' '+(e.alt||'')).join(' ')")
        for d in data: t=t.replace(d,' ')
        m=re.findall(KATA,re.sub(r'demo1234|Bahasa Indonesia|Santolo, WiFi, Inggris|WiFi, AC, parkir|3 Tahun','',t),re.I); assert not m,(w,m)
    n=0
    for w in semua(p): cek(w); n+=1
    p.peran('wisatawan')
    for a in ("ke('detail','penginapan:1');S.f={tgl:'2020-01-01',co:'',jml:'0'};A.pesan('penginapan:1')","ke('daftar');A.daftarkan()","ke('sandi');A.gantisandi()"): p.js(a); cek(a)
    p.peran('pemilik_penginapan'); p.a('ke','form:baru'); p.a('simpan'); cek('form')
@uji('Area sentuh minimal 48 px di semua layar')
def _(p):
    for w in semua(p):
        k=p.js("[...document.querySelectorAll('#app button,#app input:not([type=file]),#app select,#app textarea,#app label.up')].filter(e=>getComputedStyle(e).visibility!=='hidden').map(e=>[e.innerText||e.id,Math.round(e.getBoundingClientRect().width),Math.round(e.getBoundingClientRect().height)]).filter(a=>a[1]<48||a[2]<48)"); assert not k,(w,k)
@uji('Ikon di tengah lingkaran dan kotak unggah tersusun ke bawah')
def _(p):
    q="[...document.querySelectorAll('.bul,.lay i')].filter(e=>{const a=e.getBoundingClientRect(),b=e.firstElementChild.getBoundingClientRect();return Math.abs(a.x+a.width/2-b.x-b.width/2)>1||Math.abs(a.y+a.height/2-b.y-b.height/2)>1}).length"
    assert p.js(q)==0; p.peran('wisatawan'); assert p.js(q)==0; p.pesan('wisata:1',tgl=H(2)); assert p.js("(()=>{const a=[...document.querySelectorAll('.up>svg,.up>span,.up>small')].map(e=>e.getBoundingClientRect());return a[0].bottom<=a[1].top&&a[1].bottom<=a[2].top+1})()")
@uji('Tidak ada yang melebar keluar layar (320 dan 393 px), tanpa emoji')
def _(p):
    for q in (p,P(p.br,320,640)):
        for w in semua(q):
            k=q.js("[...document.querySelectorAll('#layar .scroll, #lapis .sh')].some(e=>e.scrollWidth>e.clientWidth+1)||document.documentElement.scrollWidth>innerWidth"); assert not k,w
            assert not re.search('[\U0001F000-\U0001FAFF\u2600-\u27BF]',q.t('#app')),w
        assert not q.er,q.er
with sync_playwright() as pw:
    br=pw.chromium.launch(executable_path=CH,args=['--no-sandbox'])
    for n,f in U_:
        p=P(br); p.br=br
        try: f(p); assert not p.er,p.er; print('LULUS ',n); hasil.append(1)
        except Exception as e: tb=traceback.extract_tb(e.__traceback__); print('GAGAL ',n,'\n       baris',[t.lineno for t in tb if t.filename.endswith('uji.py')],repr(e)[:420].replace('\\n',' ')); hasil.append(0)
        p.c.close()
    if G:
        p=P(br); p.br=br; p.foto('00_peran')
        for i,(r,x) in enumerate(semua(p)): p.foto(f'{i+1:02d}_{r}_{x}'.replace(':','-'))
    br.close()
print(f'\n{sum(hasil)} dari {len(hasil)} uji lulus'); sys.exit(0 if all(hasil) else 1)
