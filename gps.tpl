<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="referrer" content="no-referrer">
<title>Mobitel 5G Coverage Check</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#eff5fc;color:#132c49;font:16px/1.5 system-ui,sans-serif}main{margin:5vh auto;width:min(92%,480px)}header{font-size:24px;font-weight:800;letter-spacing:-1px;margin-bottom:18px}i{color:#e50056}section{padding:clamp(20px,5vw,32px);background:white;border:1px solid #dee8f3;border-radius:22px;box-shadow:0 14px 44px #1736550c}h1{font-size:28px;line-height:1.2;margin:14px 0}p,small{color:#526881}button,input,a{display:block;font:inherit;border-radius:12px;padding:14px;width:100%;text-align:center}button{background:#e50056;font-weight:bold;border:none;color:white;cursor:pointer}button:disabled{opacity:.65}a{color:#075ec5;font-weight:600}small{display:block;margin-top:14px}output{display:block;margin-top:16px;padding:16px;border-radius:12px;background:#fff3de;color:#724208;white-space:pre-line;overflow-wrap:anywhere}output:empty,[hidden]{display:none}output.good{background:#def8ed;color:#075f45}output:first-line{font-weight:bold}input{border:1px solid #c3d3e3;margin:12px 0;text-align:left}canvas{display:block;width:min(100%,310px);margin:auto}svg{color:#076ae5}
</style>
<main><header>5G <i>AERO</i></header><section>
<svg width="48" height="48" viewBox="0 0 48 48" stroke="currentColor" stroke-width="3" fill="none"><circle cx="24" cy="24" r="16"/><circle cx="24" cy="24" r="6" fill="currentColor"/><path d="M24 1v10m0 26v10M1 24h10m26 0h10"/></svg>
<h1>Mobitel 5G Coverage Check</h1>

<style>/*CSS*/

#result.good,#result.average,#result.weak,#result.bad{font-size:18px;font-weight:700;display:flex;align-items:center;gap:14px;line-height:1.35;white-space:normal}
#result.good{font-size:18px;font-weight:700;--mark:#008451}
#result.bad{background:#fff0f1;color:#8d172b;--mark:#cf2544}
#result.average{background:#fff5bb;color:#644900;--mark:#e6b900}
#result.average svg g{stroke:#4a3600}
#result.weak{background:#ffe6ce;color:#853400;--mark:#cc5400}
#result svg{flex:none;width:44px;height:44px;color:var(--mark);animation:appear .38s ease-out both}
#result path{stroke-dasharray:1;animation:draw .36s ease-out .18s both}
#result.bad path{animation-duration:.22s}
#result path+path{animation-delay:.38s}
@keyframes appear{0%{transform:scale(.5);opacity:0}70%{transform:scale(1.08)}100%{transform:scale(1);opacity:1}}
@keyframes draw{from{stroke-dashoffset:1}to{stroke-dashoffset:0}}
@media(prefers-reduced-motion:reduce){#result svg,#result path{animation:none}}
#gpsMap{height:clamp(260px,42vh,400px);border-radius:14px;margin-top:14px}
#gpsMap a{display:inline;padding:0;font:inherit}
#gpsMap .leaflet-control-zoom a{display:block;font-size:21px;line-height:30px}
#gpsMap svg{max-width:none}

.pin{background:#f12e49;border:3px solid white;border-radius:50% 50% 50% 0;transform:rotate(-45deg);width:34px;height:34px;box-shadow:0 3px 9px #0005}.pin:after{content:'';display:block;background:white;width:10px;height:10px;border-radius:50%;margin:9px}
</style>
<output id="result" aria-live="polite"></output><div id="panel" hidden><div id="gpsMap" aria-label="Your location on the map"></div>
<div style="margin:10px 0"><small id="limitMessage" role="status" style="display:block;color:#994500;margin-top:4px"></small></div><small id="tiles"></small>
</div>


</section></main>
<script>/*LIB*/
</script><script>
const out=document.querySelector('output')

function show(text,state=''){
 if(!state){out.className='';out.textContent=text;return}
 if(out.className===state)return
 out.className=state
 const strokes=state!=='bad'?['M12 24l8 8 16-17']:['M16 16l16 16','M32 16L16 32']
 out.innerHTML='<svg aria-hidden="true" viewBox="0 0 48 48"><circle cx="24" cy="24" r="23" fill="currentColor"/><g stroke="white" stroke-width="4" stroke-linecap="round" stroke-linejoin="round" fill="none">'+strokes.map(d=>'<path pathLength="1" d="'+d+'"/>').join('')+'</g></svg>'
 const label=document.createElement('span')
 label.textContent=text
 out.append(label)
}
/*CLASSIFY*/
const coverageRows=COVERAGE_ROWS
function start(){


 const panel=document.getElementById('panel')
 let map,pin,origin,accuracy,circle,blocked
 function place(p,manual=false){
  if(blocked(p)){pin.setLatLng(selected);return}
  selected=p;pin.setLatLng(p)
  if(!manual){
   circle.setLatLng(p).setRadius(accuracy)
   map.invalidateSize({pan:false})
   map.fitBounds(p.toBounds(Math.max(80,accuracy*2.5)),{maxZoom:18,animate:false})
  }
  evaluatePin(p.lat,p.lng,manual?0:accuracy,manual)
 }
 let selected
 function locate(a,b,r){

  document.querySelector('h1').textContent='Mobitel 5G Coverage Check'
  origin=L.latLng(a,b);accuracy=r
  panel.hidden=false
  if(!map){
   map=L.map('gpsMap',{maxZoom:19})
   // Esri can return a grey placeholder with HTTP 200. Inspect it before displaying.
   const cache=new Map()
   function streetTile(z,x,y){
    const path=z+'/'+y+'/'+x
    if(cache.has(path))return cache.get(path)
    const task=new Promise(resolve=>{
     const image=new Image()
     image.crossOrigin='anonymous'
     image.onerror=()=>resolve(null)
     image.onload=()=>{
      const sample=document.createElement('canvas')
      sample.width=sample.height=16
      const ctx=sample.getContext('2d')
      ctx.drawImage(image,0,0,16,16)
      const pixels=ctx.getImageData(0,0,16,16).data
      let grey=0,uniform=true
      for(let i=0;i<pixels.length;i+=4){
       const r=pixels[i],g=pixels[i+1],b=pixels[i+2]
       if(r>=195&&r<=215&&Math.abs(r-g)<3&&Math.abs(r-b)<3)grey++
       if(Math.abs(r-pixels[0])+Math.abs(g-pixels[1])+Math.abs(b-pixels[2])>8)uniform=false
      }
      resolve(grey>225||!pixels[3]||(uniform&&z>14)?null:image)
     }
     image.src='https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/'+path
    })
    cache.set(path,task)
    if(cache.size>90)cache.delete(cache.keys().next().value)
    return task
   }
   const Streets=L.GridLayer.extend({
    createTile({x,y,z},done){
     const tile=document.createElement('canvas')
     tile.width=tile.height=256
     const draw=async()=>{
      for(let level=z;level>=Math.max(0,z-6);level--){
       const scale=2**(z-level)
       const image=await streetTile(level,Math.floor(x/scale),Math.floor(y/scale))
       if(!image)continue
       const size=256/scale
       tile.getContext('2d').drawImage(image,(x%scale)*size,(y%scale)*size,size,size,0,0,256,256)
       tile.dataset.sourceZoom=level
       done(null,tile)
       return
      }
      document.getElementById('tiles').textContent='Street map unavailable. Check your connection and reload.'
      done(new Error('Map unavailable'),tile)
     }
     draw()
     return tile
    }
   })
   new Streets({maxZoom:19,attribution:'&copy; <a href="https://www.esri.com/">Esri, HERE, Garmin, GeoTechnologies, Inc.</a>'}).addTo(map)
   circle=L.circle(origin,{radius:r,color:'#006ce8',weight:2,fillOpacity:.18,interactive:false}).addTo(map)
   pin=L.marker(origin,{draggable:true,icon:L.divIcon({className:'marker',html:'<div class="pin"></div>',iconSize:[34,41],iconAnchor:[17,41]})}).addTo(map)

   blocked=installLimit(map,pin,circle)
   pin.on('dragend',()=>place(pin.getLatLng(),true))
   map.on('click',e=>place(e.latlng,true))

  }
  circle.setLatLng(origin).setRadius(r)
  place(origin)
 }
 function requestLocation(){ 
  panel.hidden=true
  if(!window.isSecureContext||!navigator.geolocation)return show('Location unavailable. Open this page in a browser using HTTPS and reload this page.')
  out.textContent='Finding your location…'
  navigator.geolocation.getCurrentPosition(({coords:{latitude:a,longitude:b,accuracy:r}})=>{
   locate(a,b,r)
  },onError,{enableHighAccuracy:true,timeout:20000,maximumAge:0})
 }
 requestLocation()
 function evaluatePin(a,b,r,manual){

   if(a<5.9||a>10.1||b<79.5||b>82.4)return show('Outside the map\nCoverage unknown.')
   if(r>250)return show('Approximate location\nMove the pin to your address inside the blue circle.')
   const result=classify(coverageRows.all,a,b,r)
   if(result==='inside'){
    const quality=qualityAt(coverageRows,a,b)
    if(!quality)return show('Coverage uncertain')
    const article=quality==='Average'?'an':'a'
    show("You're in "+article+" "+(quality==='Weak'?'Low':quality)+" 5G WIFI coverage zone.",quality.toLowerCase())
   }
   else if(result==='outside')show("You're not in a 5G WIFI coverage zone.",'bad')
   else show('Coverage uncertain\nYour location is near a map boundary. Adjust the pin if needed.')
 }
 function permissionHelp(){
  const ua=navigator.userAgent
  const apple=/iPhone|iPad|iPod/i.test(ua)||(/Macintosh/.test(ua)&&navigator.maxTouchPoints>1)
  const android=/Android/i.test(ua)
  const steps=apple
   ? 'Go to Settings → Privacy & Security → Location Services. Turn on Location Services and allow your browser to use your location.'
   : android
   ? 'Turn on Settings → Location. Go to Settings → Apps → your browser → Permissions → Location. Allow access while using the app.'
   : 'Turn on Location Services in your device settings and allow location access for your browser.'
  return ['Location access denied',steps,'Reload this page.'].join('\n\n')
 }
 function onError(e){show(e.code===1?permissionHelp():e.code===3?'Location timed out\nReload this page with a clear view of the sky.':'Location unavailable\nTurn on location services and reload this page.')
 }
}
start()
/*LIMIT*/
</script></html>











