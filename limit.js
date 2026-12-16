function installLimit(map,pin,ring){
 const message=document.getElementById('limitMessage')
 const center=()=>ring.getLatLng()
 pin.on('drag',()=>{
  const c=center(),p=pin.getLatLng()
  if(c.distanceTo(p)<=ring.getRadius())return
  let lo=0,hi=1,edge=c
  for(let i=0;i<30;i++){
   const t=(lo+hi)/2
   const q=L.latLng(c.lat+(p.lat-c.lat)*t,c.lng+(p.lng-c.lng)*t)
   if(c.distanceTo(q)<=ring.getRadius()){lo=t;edge=q}else hi=t
  }
  pin.setLatLng(edge)
 })
 return p=>{
  const outside=center().distanceTo(p)>ring.getRadius()
  message.textContent=outside?'Outside the blue circle. The pin stayed in place.':''
  return outside
 }
}


