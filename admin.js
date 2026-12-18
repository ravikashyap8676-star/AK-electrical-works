const $=id=>document.getElementById(id);
let currentUser=null, currentRole=null, db=null, storage=null;
const loginCard=$("loginCard"), dashboard=$("dashboard");
function msg(id,text,isError=false){$(id).textContent=text;$(id).className="msg "+(isError?"error":"");}
function readyConfig(){
 if(!window.AK_FIREBASE_CONFIG || !window.AK_FIREBASE_CONFIG.apiKey || window.AK_FIREBASE_CONFIG.apiKey.startsWith("PASTE_")) {
  msg("loginMsg","Firebase Web App config is not added yet. Complete the setup in README.txt.",true); return false;
 }
 if(!firebase.apps.length) firebase.initializeApp(window.AK_FIREBASE_CONFIG);
 db=firebase.firestore();storage=firebase.storage();return true;
}
$("loginBtn").onclick=async()=>{
 if(!readyConfig())return;
 try{await firebase.auth().signInWithEmailAndPassword($("email").value.trim(),$("password").value);msg("loginMsg","Signed in.");}
 catch(e){msg("loginMsg",e.message,true);}
};
$("logoutBtn").onclick=()=>firebase.auth().signOut();
firebase.auth().onAuthStateChanged(async user=>{
 currentUser=user;
 if(!user){loginCard.hidden=false;dashboard.hidden=true;return;}
 if(!db&&!readyConfig()){await firebase.auth().signOut();return;}
 try{
  const doc=await db.collection("users").doc(user.uid).get();
  if(!doc.exists || !["owner","staff"].includes(doc.data().role)){msg("loginMsg","Access not assigned. Ask the Owner to add your account role.",true);await firebase.auth().signOut();return;}
  currentRole=doc.data().role;
  loginCard.hidden=true;dashboard.hidden=false;
  $("roleLabel").textContent=`Signed in as ${user.email} · Role: ${currentRole.toUpperCase()}`;
  $("productPrice").disabled=currentRole!=="owner";
  $("productPrice").closest("label").querySelector("input").title=currentRole==="owner"?"Owner can edit price":"Only Owner can edit price";
  $("productPrice").closest("label").style.opacity=currentRole==="owner"?"1":".55";
  $("productPrice").required=false;
  $("bulkImportCard").hidden=currentRole!=="owner";
  await loadProducts();
 }catch(e){msg("loginMsg",e.message,true);await firebase.auth().signOut();}
});
let productsCache=[];
async function loadProducts(){
 const snap=await db.collection("products").orderBy("name").get();
 productsCache=snap.docs.map(d=>({id:d.id,...d.data()}));renderProducts();
}
function renderProducts(){
 const q=$("filter").value.toLowerCase();
 const arr=productsCache.filter(p=>(p.name||"").toLowerCase().includes(q)||(p.category||"").toLowerCase().includes(q));
 $("productList").innerHTML=arr.map(p=>`<article class="product-row">
 <img src="${escapeHtml(p.imageUrl||"images/logo.png")}" alt="">
 <div class="details"><b>${escapeHtml(p.name||"")}</b><small>${escapeHtml(p.category||"")} · ${p.active?"Visible":"Hidden"}${currentRole==="owner"&&p.price!=null?" · Price: "+escapeHtml(String(p.price)):""}</small></div>
 <button data-edit="${escapeHtml(p.id)}" class="mini">Edit</button>${currentRole==="owner"?`<button data-delete="${escapeHtml(p.id)}" class="mini danger">Delete</button>`:""}</article>`).join("")||"<p>No products found.</p>";
 document.querySelectorAll("[data-edit]").forEach(b=>b.onclick=()=>editProduct(b.dataset.edit));
 document.querySelectorAll("[data-delete]").forEach(b=>b.onclick=()=>deleteProduct(b.dataset.delete));
}
function escapeHtml(s){return String(s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
function editProduct(id){
 const p=productsCache.find(x=>x.id===id);if(!p)return;
 $("productId").value=id;$("productName").value=p.name||"";$("productCategory").value=p.category||"Other";
 $("productDescription").value=p.description||"";$("productActive").checked=p.active!==false;
 $("productPrice").value=currentRole==="owner"?(p.price??""):"";
 $("formTitle").textContent="Edit product";window.scrollTo({top:0,behavior:"smooth"});
}
$("productForm").onsubmit=async e=>{
 e.preventDefault();if(!currentUser)return;
 const id=$("productId").value;
 try{
  const data={name:$("productName").value.trim(),category:$("productCategory").value,description:$("productDescription").value.trim(),active:$("productActive").checked,updatedAt:firebase.firestore.FieldValue.serverTimestamp(),updatedBy:currentUser.uid};
  const file=$("productImage").files[0];
  if(file){
   if(!file.type.startsWith("image/")) throw new Error("Please select an image file.");
   if(file.size>5*1024*1024) throw new Error("Image must be smaller than 5 MB.");
   const safe=file.name.replace(/[^a-zA-Z0-9._-]/g,"_");
   const ref=storage.ref(`product-images/${Date.now()}_${safe}`);
   await ref.put(file,{contentType:file.type});
   data.imageUrl=await ref.getDownloadURL();
  }
  if(currentRole==="owner"){
   data.price=$("productPrice").value===""?firebase.firestore.FieldValue.delete():Number($("productPrice").value);
  }
  if(id){await db.collection("products").doc(id).update(data);}else{data.createdAt=firebase.firestore.FieldValue.serverTimestamp();data.createdBy=currentUser.uid;await db.collection("products").add(data);}
  msg("formMsg","Product saved successfully.");resetForm();await loadProducts();
 }catch(err){msg("formMsg",err.message,true);}
};
function resetForm(){$("productForm").reset();$("productId").value="";$("formTitle").textContent="Add product";$("productActive").checked=true;}
$("resetBtn").onclick=resetForm;
$("filter").oninput=renderProducts;
async function deleteProduct(id){
 if(!confirm("Delete this product?"))return;
 try{await db.collection("products").doc(id).delete();await loadProducts();}
 catch(e){msg("formMsg",e.message,true);}
}

// Owner-only safe bulk import. Uses deterministic product IDs and never overwrites existing documents.
let bulkRows=[];
$("bulkFile").addEventListener("change",async e=>{
 bulkRows=[];$("bulkImportBtn").disabled=true;$("bulkPreview").textContent="";$("bulkMsg").textContent="";
 if(currentRole!=="owner"){msg("bulkMsg","Only Owner can import products.",true);return;}
 const file=e.target.files&&e.target.files[0];if(!file)return;
 try{
  const parsed=JSON.parse(await file.text());
  if(!Array.isArray(parsed)||parsed.length===0)throw new Error("Invalid import file.");
  const seen=new Set();
  bulkRows=parsed.map((p,i)=>{
   const id=String(p.productId||"").trim(),name=String(p.name||"").trim(),category=String(p.category||"").trim(),qty=Number(p.stockQty);
   if(!id||!name||!category||!Number.isSafeInteger(qty)||qty<0)throw new Error(`Invalid product row ${i+1}.`);
   if(seen.has(id))throw new Error(`Duplicate product ID in file: ${id}`);seen.add(id);
   return {id,name,brand:String(p.brand||""),category,stockQty:qty,active:p.active===true};
  });
  $("bulkPreview").textContent=`Validated ${bulkRows.length} products. Prices are blank. Existing Firestore IDs will be skipped.`;
  $("bulkImportBtn").disabled=false;
 }catch(err){bulkRows=[];msg("bulkPreview",err.message,true);}
});
$("bulkImportBtn").addEventListener("click",async()=>{
 if(currentRole!=="owner"||!currentUser||!bulkRows.length)return;
 if(!confirm(`Import up to ${bulkRows.length} products? Existing IDs will be skipped; no existing data will be overwritten.`))return;
 const btn=$("bulkImportBtn");btn.disabled=true;let added=0,skipped=0,failed=0;
 try{
  for(let start=0;start<bulkRows.length;start+=400){
   const chunk=bulkRows.slice(start,start+400);const refs=chunk.map(p=>db.collection("products").doc(p.id));
   const existing=await Promise.all(refs.map(r=>r.get()));
   const batch=db.batch();let batchAdds=0;
   existing.forEach((snap,i)=>{
    if(snap.exists){skipped++;return;}
    const p=chunk[i];batch.set(refs[i],{
     name:p.name,brand:p.brand,category:p.category,description:p.brand?`${p.brand} · ${p.name}`:p.name,
     stockQty:p.stockQty,active:p.active,imageUrl:"images/logo.png",
     createdAt:firebase.firestore.FieldValue.serverTimestamp(),createdBy:currentUser.uid,
     importedAt:firebase.firestore.FieldValue.serverTimestamp(),importSource:"safe-import-prep"
    });batchAdds++;
   });
   if(batchAdds){await batch.commit();added+=batchAdds;}
   $("bulkMsg").textContent=`Progress: ${Math.min(start+chunk.length,bulkRows.length)}/${bulkRows.length} checked · ${added} added · ${skipped} already existed.`;
  }
  msg("bulkMsg",`Import finished: ${added} added, ${skipped} existing IDs skipped. No existing product was overwritten.`);
  await loadProducts();
 }catch(err){failed=1;msg("bulkMsg",`Import stopped: ${err.message}. Added ${added}; skipped ${skipped}. You can safely run again; existing IDs will be skipped.`,true);}
 finally{btn.disabled=false;}
});
