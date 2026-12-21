/* Bahasa: L(teks Indonesia, teks Inggris) */
let BHS='id',GESER=0;
const L=(a,b)=>BHS==='id'?a:b;
const $=s=>document.querySelector(s);
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const kini=()=>Date.now()+GESER;
const iso=d=>d.getFullYear()+'-'+String(d.getMonth()+1).padStart(2,'0')+'-'+String(d.getDate()).padStart(2,'0');
const hari=n=>{const d=new Date(kini());d.setDate(d.getDate()+n);return iso(d)};
const rp=n=>'Rp'+Math.round(n).toLocaleString('id-ID');
const BLN=[['Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'],['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec']];
const tgl=s=>{if(!s)return'';const[y,m,d]=s.split('-').map(Number);return d+' '+BLN[BHS==='id'?0:1][m-1]+' '+y};
const selisih=(a,b)=>Math.round((Date.parse(b+'T00:00Z')-Date.parse(a+'T00:00Z'))/864e5);
const bulat=v=>/^\d+$/.test(String(v).trim())?parseInt(v,10):NaN;
const kode=p=>{const h='ABCDEFGHJKMNPQRSTUVWXYZ23456789',b=crypto.getRandomValues(new Uint8Array(8));return p+'-'+[...b].map(x=>h[x%h.length]).join('')};
const JAM24=864e5;

/* Data contoh: nama, harga, lokasi, fasilitas dari database/seeders. Jumlah kamar adalah contoh (kosong di seeder). */
const DB={
 akun:[
  {id:1,nama:'Budi Santoso',email:'wisatawan@demo.com',sandi:'demo1234',peran:'wisatawan',status:'aktif'},
  {id:2,nama:'Sari Dewi',email:'sari@demo.com',sandi:'demo1234',peran:'wisatawan',status:'aktif'},
  {id:3,nama:'Rudi Hermawan',email:'pemilik@demo.com',sandi:'demo1234',peran:'pemilik_wisata',status:'aktif'},
  {id:4,nama:'Yuni Astuti',email:'penginapan@demo.com',sandi:'demo1234',peran:'pemilik_penginapan',status:'aktif'},
  {id:5,nama:'Dedi Suryana',email:'guide@demo.com',sandi:'demo1234',peran:'tour_guide',status:'aktif'},
  {id:6,nama:'Admin',email:'admin@demo.com',sandi:'demo1234',peran:'admin',status:'aktif'},
  {id:7,nama:'Asep Nugraha',email:'asep@demo.com',sandi:'demo1234',peran:'pemilik_penginapan',status:'menunggu'},
  {id:8,nama:'Maya Puspita',email:'maya@demo.com',sandi:'demo1234',peran:'pemilik_wisata',status:'menunggu'}],
 wisata:[
  {id:1,nama:'Gunung Papandayan',lokasi:'Cisurupan, Garut',harga:35000,stok:100,ds:'Wisata gunung populer dengan pemandangan indah.',foto:'papandayan',pemilik:3},
  {id:2,nama:'Pantai Santolo',lokasi:'Pameungpeuk, Garut',harga:20000,stok:100,ds:'Pantai indah dengan pasir putih.',foto:'santolo',pemilik:3},
  {id:3,nama:'Situ Bagendit',lokasi:'Banyuresmi, Garut',harga:15000,stok:100,ds:'Danau wisata terkenal di Garut.',foto:'bagendit',pemilik:null}],
 penginapan:[
  {id:1,nama:'Hotel Cipanas Garut',lokasi:'Tarogong Kaler, Garut',harga:375000,kamar:15,fas:'Kolam air panas, WiFi, parkir, restoran',ds:'Penginapan nyaman dekat kawasan wisata Cipanas Garut.',foto:'cipanas',pemilik:4},
  {id:2,nama:'Villa Darajat Pass',lokasi:'Samarang, Garut',harga:500000,kamar:8,fas:'Villa keluarga, pemandangan alam, kolam renang',ds:'Villa dengan suasana pegunungan dan udara sejuk.',foto:'darajat',pemilik:4},
  {id:3,nama:'Santolo Beach Inn',lokasi:'Pameungpeuk, Garut',harga:300000,kamar:20,fas:'Dekat pantai, kamar AC, parkir',ds:'Penginapan dekat Pantai Santolo untuk liburan keluarga.',foto:'',pemilik:null}],
 guide:[
  {id:1,nama:'Rina Mulyani',bahasa:'Indonesia, Sunda',kontak:'081234567890',harga:150000,alam:'3 Tahun',ds:'Tour guide ramah untuk wisata alam dan budaya Garut.',pemilik:null},
  {id:2,nama:'Dedi Suryana',bahasa:'Indonesia, Sunda',kontak:'082112345678',harga:175000,alam:'5 Tahun',ds:'Berpengalaman mendampingi wisatawan ke Papandayan dan Darajat.',pemilik:5},
  {id:3,nama:'Tika Lestari',bahasa:'Indonesia, Inggris',kontak:'083812345678',harga:200000,alam:'4 Tahun',ds:'Cocok untuk wisatawan lokal maupun mancanegara.',pemilik:null}],
 pesanan:[]};
let NO=100;
const cari=(j,id)=>DB[j].find(x=>x.id===+id);
const AWAL={wisata:'ETK',penginapan:'HTL',guide:'GDE'};

/* ---- Aturan bisnis ---- */
const aktif=p=>p.status!=='batal';
function kamarTerpakai(pid,ci,co){let m=0;for(let i=0,n=selisih(ci,co);i<n;i++){const d=new Date(ci+'T12:00');d.setDate(d.getDate()+i);const h=iso(d);
 m=Math.max(m,DB.pesanan.filter(p=>p.jenis==='penginapan'&&p.ref===pid&&aktif(p)&&p.tgl<=h&&h<p.co).reduce((a,p)=>a+p.jml,0))}return m}
const kamarSisa=(p,ci,co)=>p.kamar-kamarTerpakai(p.id,ci,co);
const puncakKamar=p=>DB.pesanan.filter(o=>o.jenis==='penginapan'&&o.ref===p.id&&aktif(o)&&o.co>hari(0)).reduce((a,o)=>Math.max(a,kamarTerpakai(p.id,o.tgl,o.co)),0);
const guidePenuh=(gid,t)=>DB.pesanan.some(p=>p.jenis==='guide'&&p.ref===gid&&aktif(p)&&p.tgl===t);
const pesananAktif=(j,id)=>DB.pesanan.filter(p=>p.jenis===j&&p.ref===id&&aktif(p)&&(p.co||p.tgl)>=hari(0)).length;
function hitung(j,x,f){const n=bulat(f.jml);if(!(n>=1))return 0;if(j==='penginapan'){const m=f.tgl&&f.co?selisih(f.tgl,f.co):0;return m>0?x.harga*m*n:0}return x.harga*n}
/* Pemeriksaan pesanan. Server wajib mengulang semua ini. */
function periksa(j,x,f){const e={},n=bulat(f.jml);
 if(!f.tgl)e.tgl=L('Pilih tanggal dulu.','Choose a date first.');
 else if(f.tgl<hari(0))e.tgl=L('Tanggal sudah lewat. Pilih hari ini atau setelahnya.','This date has passed. Choose today or later.');
 if(j==='penginapan'){if(!f.co)e.co=L('Pilih tanggal check-out.','Choose a check-out date.');else if(f.tgl&&f.co<=f.tgl)e.co=L('Check-out harus setelah check-in.','Check-out must be after check-in.')}
 if(!(n>=1))e.jml=L('Isi angka bulat, minimal 1.','Enter a whole number, at least 1.');
 if(!e.jml&&j==='wisata'&&n>x.stok)e.jml=x.stok?L(`Stok tersisa ${x.stok} tiket.`,`Only ${x.stok} tickets left.`):L('Tiket habis.','Tickets are sold out.');
 if(!Object.keys(e).length&&j==='penginapan'){const s=kamarSisa(x,f.tgl,f.co);if(n>s)e.jml=s>0?L(`Tersisa ${s} kamar pada tanggal itu.`,`Only ${s} rooms left on those dates.`):L('Kamar penuh pada tanggal itu.','Fully booked on those dates.')}
 if(!e.tgl&&j==='guide'&&guidePenuh(x.id,f.tgl))e.tgl=L('Pemandu sudah dipesan pada tanggal itu.','This guide is already booked on that date.');
 return e}
function buatPesanan(j,x,f,uid){const p={id:++NO,jenis:j,ref:x.id,uid,nama:x.nama,lokasi:x.lokasi||'',harga:x.harga,jml:bulat(f.jml),tgl:f.tgl,co:j==='penginapan'?f.co:'',catatan:f.catatan||'',total:hitung(j,x,f),status:'belum',metode:'',bukti:'',alasan:'',kode:kode(AWAL[j]),mulai:kini()};
 if(j==='wisata')x.stok-=p.jml;DB.pesanan.unshift(p);return p}
function batalkan(p,sebab){if(!aktif(p))return;p.status='batal';p.alasan='';p.sebab=sebab;if(p.jenis==='wisata'){const w=cari('wisata',p.ref);if(w)w.stok+=p.jml}}
const batas=p=>p.mulai+JAM24;
const kedaluwarsa=()=>DB.pesanan.forEach(p=>{if(p.status==='belum'&&kini()>=batas(p))batalkan(p,'waktu')});
const punya={wifi:/wifi/i,ac:/\bac\b/i,kolam_renang:/kolam renang/i,parkir:/parkir/i,restoran:/restoran/i};
const rekomendasi=(a,fs)=>DB.penginapan.filter(p=>p.harga<=a&&(!fs||punya[fs].test(p.fas))).sort((x,y)=>x.harga-y.harga);

/* Gambar struk contoh, berlabel CONTOH */
function struk(p){const c=document.createElement('canvas');c.width=600;c.height=720;const g=c.getContext('2d');g.fillStyle='#fff';g.fillRect(0,0,600,720);g.fillStyle='#46604c';g.fillRect(0,0,600,90);
 g.fillStyle='#fff';g.font='bold 30px sans-serif';g.fillText('STRUK TRANSFER (CONTOH)',34,56);g.fillStyle='#222';
 [['Kode pesanan',p.kode],['Untuk',p.nama],['Jumlah',rp(p.total)],['Tanggal',tgl(iso(new Date(kini())))]].forEach(([a,b],i)=>{g.font='22px sans-serif';g.fillStyle='#666';g.fillText(a,34,160+i*100);g.font='bold 29px sans-serif';g.fillStyle='#222';g.fillText(b,34,198+i*100)});
 g.save();g.translate(300,440);g.rotate(-.5);g.font='bold 120px sans-serif';g.textAlign='center';g.fillStyle='rgba(179,38,30,.16)';g.fillText('CONTOH',0,40);g.restore();
 g.font='18px sans-serif';g.fillStyle='#8f1d17';g.fillText('Bukan bukti pembayaran asli.',34,680);return c.toDataURL('image/jpeg',.8)}

(function isi(){const b=(j,id,uid,f,st,o={})=>{const p=buatPesanan(j,cari(j,id),f,uid);Object.assign(p,{status:st},o);if(st==='tunggu'||st==='lunas'){p.metode=o.metode||'Transfer Bank';p.bukti=struk(p)}return p};
 batalkan(b('wisata',2,1,{jml:1,tgl:hari(-6)},'belum'),'waktu');
 b('guide',3,2,{jml:2,tgl:hari(4)},'lunas');
 b('wisata',1,2,{jml:3,tgl:hari(5)},'tunggu',{metode:'E-Wallet'});
 b('guide',1,1,{jml:3,tgl:hari(6),catatan:''},'belum',{mulai:kini()-6*36e5});
 b('penginapan',1,1,{jml:1,tgl:hari(2),co:hari(4)},'tunggu');
 b('wisata',1,1,{jml:2,tgl:hari(2)},'lunas')})();
