const fs=require('fs'), read=f=>fs.readFileSync(f,'utf8')
const gps=read('gps.tpl')
fs.writeFileSync('gps.html',gps.replace('/*CSS*/',()=>read('leaflet.css')).replace('/*LIB*/',()=>read('leaflet.js')).replace('PNG_DATA',fs.readFileSync('overlay.png').toString('base64')))
fs.writeFileSync('QR-generator.html',gps.split('<svg')[0].replace('Mobitel 5G Coverage Check','5G AERO | QR generator')+read('qr.tpl').replace('QR_LIB',()=>read('qrcode.js')))

for(const file of ['gps.html']){
 const common=`
 body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 102% 0%,#008c58,transparent 39%),radial-gradient(ellipse at 48% 20%,#042bc4,transparent 65%),linear-gradient(145deg,#011a52,#002c82 55%,#031641)}
 header{color:white;background:none;border:0}header i,header strong i{color:#5dff92}
 button.primary,#locate,main>a[href="gps.html"]{background:linear-gradient(105deg,#073ccb,#0065c6)!important;color:white}
 section,aside{box-shadow:0 16px 44px #00133544}
 `
 const gps=`
 body{display:flex;align-items:center}
 main{margin:clamp(20px,5vh,48px) auto;width:min(92%,475px)}
 header{font-size:30px;margin-bottom:16px;text-align:center}
 section>svg{background:#e9f5ff;padding:8px;border-radius:15px}
 @media(max-width:600px){body{align-items:flex-start}h1{font-size:24px}}
 `
 fs.writeFileSync(file,read(file).replace('/*LIMIT*/',()=>read('limit.js')).replace('</style>',()=>common+gps+'</style>'))
}

fs.writeFileSync('index.html','<!doctype html><meta charset=utf-8><meta http-equiv=refresh content="0;url=gps.html"><title>Mobitel 5G Coverage Check</title><a href="gps.html">Open GPS checker</a>')

