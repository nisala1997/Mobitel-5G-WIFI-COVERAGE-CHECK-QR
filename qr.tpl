<h1>Create a common QR code</h1>
<p>Enter the public HTTPS link to your hosted gps.html page. Test the link on mobile data before printing.</p>
<form><label>Customer page URL<input type="url" required placeholder="https://your-domain.lk/gps.html"></label><button>Generate QR code</button></form>
<output aria-live="polite"></output><canvas hidden></canvas><a hidden download="5G-AERO-QR.png">Download QR as PNG</a>
<small>Generate once for all customers. Keep this URL unchanged after printing. The QR contains only the link.</small></section></main>
<script>QR_LIB
</script><script>
const form=document.querySelector('form'),field=document.querySelector('input'),canvas=document.querySelector('canvas'),link=document.querySelector('a'),msg=document.querySelector('output')
form.oninput=()=>{canvas.hidden=link.hidden=true;msg.textContent=''}
form.onsubmit=e=>{
 e.preventDefault();form.oninput()
 try{
 const url=new URL(field.value)
 if(url.protocol!=='https:'||url.username||url.password||!url.hostname.includes('.')||/^(127\.|10\.|192\.168\.|172\.(1[6-9]|2\d|3[01])\.)|\.(local|localhost|test|invalid)$/.test(url.hostname))throw Error()
 const qr=qrcode(0,'M');qr.addData(url.href);qr.make()
 const n=qr.getModuleCount(),s=Math.ceil(1200/(n+8))
 canvas.width=canvas.height=(n+8)*s
 const ctx=canvas.getContext('2d')
 ctx.fillStyle='white';ctx.fillRect(0,0,canvas.width,canvas.height);ctx.fillStyle='black'
 for(let y=0;y<n;y++)for(let x=0;x<n;x++)if(qr.isDark(y,x))ctx.fillRect((x+4)*s,(y+4)*s,s,s)
 link.href=canvas.toDataURL();link.hidden=canvas.hidden=false;msg.textContent=url.href
 }catch{msg.textContent='Enter a valid public HTTPS link. Shorten the URL if necessary.'}
}
</script></html>

