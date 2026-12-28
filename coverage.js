// Rows are [south,north,west1,east1,...] in integer microdegrees.
// Compare the horizontal extent of the accuracy disk in each intersecting row.
function classify(rows,lat,lng,radius){
 const x=lng*1e6,y=lat*1e6
 const dy=radius/0.111195
 const aspect=Math.cos(lat*Math.PI/180)
 let hit=false,full=true,through=y-dy
 for(const row of rows){
  const [south,north]=row
  if(north<y-dy)continue
  if(south>y+dy)break
  if(south>through)full=false
  through=north
  const offset=Math.max(south-y,y-north,0)
  const width=Math.sqrt(Math.max(0,dy*dy-offset*offset))/aspect
  let contained=false
  for(let i=2;i<row.length;i+=2){
   if(row[i]>x+width)break
   if(row[i+1]<x-width)continue
   if(radius===0)return 'inside'
   hit=true
   if(row[i]<=x-width&&row[i+1]>=x+width)contained=true
  }
  if(!contained)full=false
 }
 return !hit?'outside':full&&through>=y+dy?'inside':'edge'
}

// Keep accuracy checks on the union. Rate the pin itself, preferring the
// stronger band where two polygons share an edge.
function qualityAt(data,lat,lng){
 return ['Good','Average','Weak'].find(name=>classify(data[name],lat,lng,0)==='inside')
}
