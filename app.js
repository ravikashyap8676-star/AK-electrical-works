const phone="919315063332";
let products=[
 {name:"VC Mobile Display",cat:"Displays",desc:"Model compatibility: ask on WhatsApp",image:"images/display-vc.jpg"},
 {name:"MJS HD++ Display",cat:"Displays",desc:"Ask for available phone models",image:"images/display-mjs.jpg"},
 {name:"YC Mobile Display",cat:"Displays",desc:"Display spare part enquiry",image:"images/display-yc.jpg"},
 {name:"Mobile Display Assembly",cat:"Displays",desc:"Screen assembly availability enquiry",image:"images/display-assembly.jpg"},
 {name:"OLED Display Assembly",cat:"Displays",desc:"Confirm exact model before ordering",image:"images/display-oled.jpg"},
 {name:"Mobile Back Panel",cat:"Covers",desc:"Phone back panel / housing enquiry",image:"images/phone-back.jpg"},
 {name:"Mobile Back Covers",cat:"Covers",desc:"Different designs and models",image:"images/back-covers.jpg"},
 {name:"Protective Mobile Covers",cat:"Covers",desc:"Ask for model-wise cover availability",image:"images/phone-covers-1.jpg"},
 {name:"Camera Lens Protectors",cat:"Accessories",desc:"Camera protection accessories",image:"images/camera-protectors.jpg"},
 {name:"Mobile Cases",cat:"Covers",desc:"Protective cases for selected models",image:"images/phone-covers-2.jpg"}
];
let category="All";
let language=localStorage.getItem("akLanguage")||"en";
let cart=[];
try{cart=JSON.parse(localStorage.getItem("akEnquiryCart")||"[]");if(!Array.isArray(cart))cart=[];}catch(e){cart=[];}
const grid=document.getElementById("productGrid"),search=document.getElementById("search");
const labels={
 en:{search:"Search products...",empty:"No matching products. Try another search.",add:"Add to cart",enquire:"Buy / Enquire",cartEmpty:"Your cart is empty.",qty:"Qty",compat:"Please share model compatibility, prices and availability."},
 hi:{search:"प्रोडक्ट खोजें...",empty:"कोई प्रोडक्ट नहीं मिला। दूसरी खोज करें।",add:"कार्ट में जोड़ें",enquire:"पूछताछ करें",cartEmpty:"आपकी कार्ट खाली है।",qty:"मात्रा",compat:"कृपया मॉडल की अनुकूलता, कीमत और उपलब्धता बताएं।"}
};
function productMessage(p){return language==="hi"?`नमस्ते AK ELECTRICAL WORKS, मुझे इस प्रोडक्ट के बारे में जानकारी चाहिए: ${p.name}। कृपया मॉडल, कीमत और उपलब्धता बताएं।`:`Hello AK ELECTRICAL WORKS, I want to enquire about: ${p.name}. Please share model compatibility, price and availability.`}
function persistCart(){localStorage.setItem("akEnquiryCart",JSON.stringify(cart));}
function escapeHtml(value){
 return String(value??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
}
function safeImageUrl(value){
 const raw=String(value||"").trim();
 if(/^https:\/\//i.test(raw) || /^images\/[a-z0-9._/-]+$/i.test(raw)) return raw;
 return "images/logo.png";
}
function render(){
 const q=String(search.value||"").trim().toLocaleLowerCase();
 const list=products.filter(p=>(category==="All"||p.cat===category)&&
   (String(p.name||"")+" "+String(p.cat||"")+" "+String(p.desc||"")).toLocaleLowerCase().includes(q));
 grid.innerHTML=list.map(p=>{
   const name=String(p.name||"Product");
   const rawCat=String(p.cat||"Accessories");
   const cat=rawCat.toLowerCase()==="back covers"?"Covers":rawCat;
   const desc=String(p.desc||"Enquire on WhatsApp");
   const image=safeImageUrl(p.image);
   const message=productMessage({name});
   return `<article class="product"><img class="product-photo" src="${escapeHtml(image)}" alt="${escapeHtml(name)}" loading="lazy"><div class="product-body"><small>${escapeHtml(cat)}</small><h3>${escapeHtml(name)}</h3><p>${escapeHtml(desc)}</p><div class="product-actions"><button class="add-cart" data-name="${escapeHtml(name)}">${labels[language].add}</button><a class="order" target="_blank" rel="noopener" href="https://wa.me/${phone}?text=${encodeURIComponent(message)}">${labels[language].enquire}</a></div></div></article>`;
 }).join("")||`<p class="muted">${labels[language].empty}</p>`;
 document.querySelectorAll(".add-cart").forEach(b=>b.addEventListener("click",()=>addToCart(b.dataset.name)));
}
function addToCart(name){const found=cart.find(x=>x.name===name);if(found)found.qty++;else cart.push({name,qty:1});persistCart();renderCart();openCart();}
function renderCart(){
 document.getElementById("cartCount").textContent=cart.reduce((n,x)=>n+x.qty,0);
 const box=document.getElementById("cartItems");
 box.innerHTML=cart.length?cart.map((x,i)=>`<div class="cart-row"><span>${escapeHtml(x.name)}<small>${labels[language].qty}: ${Math.max(1,Number(x.qty)||1)}</small></span><div><button data-dec="${i}" aria-label="Decrease quantity">−</button><button data-inc="${i}" aria-label="Increase quantity">+</button><button data-remove="${i}" aria-label="Remove item">×</button></div></div>`).join(""):`<p class="muted">${labels[language].cartEmpty}</p>`;
 box.querySelectorAll("[data-dec]").forEach(b=>b.onclick=()=>{const i=+b.dataset.dec;cart[i].qty--;if(cart[i].qty<1)cart.splice(i,1);persistCart();renderCart();});
 box.querySelectorAll("[data-inc]").forEach(b=>b.onclick=()=>{cart[+b.dataset.inc].qty++;persistCart();renderCart();});
 box.querySelectorAll("[data-remove]").forEach(b=>b.onclick=()=>{cart.splice(+b.dataset.remove,1);persistCart();renderCart();});
}
function openCart(){const panel=document.getElementById("cartPanel");panel.classList.add("open");panel.setAttribute("aria-hidden","false");}
function closeCart(){const panel=document.getElementById("cartPanel");panel.classList.remove("open");panel.setAttribute("aria-hidden","true");}
function setLanguage(next){
 language=next;localStorage.setItem("akLanguage",language);document.documentElement.lang=language;
 document.querySelectorAll("[data-en][data-hi]").forEach(el=>{el.innerHTML=el.dataset[language];});
 document.getElementById("langBtn").textContent=language==="en"?"हिंदी":"English";
 search.placeholder=labels[language].search;
 render();renderCart();
}
document.querySelectorAll(".filters button").forEach(b=>b.addEventListener("click",()=>{document.querySelector(".filters .active")?.classList.remove("active");b.classList.add("active");category=b.dataset.category;render();}));
search.addEventListener("input",render);
document.getElementById("year").textContent=new Date().getFullYear();
document.getElementById("menuBtn").addEventListener("click",()=>{const n=document.getElementById("mainNav");n.classList.toggle("nav-open");});
document.querySelectorAll("#mainNav a").forEach(a=>a.addEventListener("click",()=>document.getElementById("mainNav").classList.remove("nav-open")));
document.getElementById("langBtn").addEventListener("click",()=>setLanguage(language==="en"?"hi":"en"));
document.getElementById("cartBtn").addEventListener("click",openCart);
document.getElementById("closeCart").addEventListener("click",closeCart);
document.getElementById("clearCart").addEventListener("click",()=>{cart=[];persistCart();renderCart();});
document.getElementById("sendCart").addEventListener("click",()=>{
 if(!cart.length){alert(language==="hi"?"पहले कार्ट में प्रोडक्ट जोड़ें।":"Please add a product first.");return;}
 const lines=cart.map(x=>`- ${x.name} (Qty: ${x.qty})`).join("\n");
 const intro=language==="hi"?"नमस्ते AK ELECTRICAL WORKS, मुझे इन प्रोडक्ट्स की पूछताछ करनी है:":"Hello AK ELECTRICAL WORKS, I want to enquire about these products:";
 const msg=`${intro}\n${lines}\n${labels[language].compat}`;
 window.open(`https://wa.me/${phone}?text=${encodeURIComponent(msg)}`,"_blank","noopener");
});
function sendForm(form,type){
 const data=new FormData(form);let msg="";
 if(type==="repair"){
  msg=`${language==="hi"?"मोबाइल रिपेयरिंग रिक्वेस्ट":"Mobile repair request"}\nName: ${data.get("name")}\nMobile: ${data.get("mobile")}\nModel: ${data.get("model")}\nIssue: ${data.get("issue")}\nDetails: ${data.get("details")||"-"}`;
 }else{
  msg=`${language==="hi"?"होलसेल / बल्क पूछताछ":"Wholesale / bulk enquiry"}\nName / Shop: ${data.get("name")}\nMobile: ${data.get("mobile")}\nProducts: ${data.get("items")}`;
 }
 window.open(`https://wa.me/${phone}?text=${encodeURIComponent(msg)}`,"_blank","noopener");
}
document.getElementById("repairForm").addEventListener("submit",e=>{e.preventDefault();sendForm(e.currentTarget,"repair");});
document.getElementById("bulkForm").addEventListener("submit",e=>{e.preventDefault();sendForm(e.currentTarget,"bulk");});

// Optional Firebase catalog sync. If Firebase is not configured, the built-in catalogue remains active.
async function loadCloudProducts(){
  try{
    if(!window.AK_FIREBASE_CONFIG || !window.AK_FIREBASE_CONFIG.apiKey) {
      console.warn("AK Firebase config is missing; using the built-in catalogue.");
      return;
    }
    if(!window.firebase || !firebase.apps.length) {
      console.warn("Firebase SDK is unavailable; using the built-in catalogue.");
      return;
    }
    const db=firebase.firestore();
    const snap=await db.collection("products").where("active","==",true).get();
    // Firestore is authoritative once reachable: an empty result means no active
    // products, not that the old sample catalogue should be shown.
    products=snap.docs.map(d=>{
      const p=d.data()||{};
      return {
        id:d.id,
        name:String(p.name||"Unnamed product"),
        cat:String(p.category||"Accessories"),
        desc:String(p.description||"Enquire on WhatsApp"),
        image:safeImageUrl(p.imageUrl||"images/logo.png")
      };
    });
    render();
  }catch(err){
    console.error("Cloud catalogue read failed. Check Firestore Rules and network.",err);
    // Keep the existing catalogue visible rather than showing a blank page.
  }
}

setLanguage(language);renderCart();loadCloudProducts();
