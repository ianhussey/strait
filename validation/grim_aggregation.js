// Independent JavaScript implementation of the GRIM aggregation calculations,
// written for the interactive explorer. It shares no code with the package.
// Run from validation/:  node grim_aggregation.js
// It writes models/grim_aggregation_javascript.csv, which
// validate_grim_aggregation.qmd compares with grim_aggregate().
// GRIM calculations. A test is {x, n, m, d, fail}: x is the reported mean as text, or null.
const Grim=(()=>{
const cache={};
// which decimal endings are possible for M = N * items at d decimals; a rounding tie counts both ways
function endings(M,d){const key=M+'|'+d;if(cache[key])return cache[key];const G=10**d,ok=new Uint8Array(G);
 for(let s=0;s<=M;s++){const a=2*s*G,lo=Math.floor(a/(2*M)),r=a-lo*2*M;if(r<=M)ok[lo%G]=1;if(r>=M)ok[(lo+1)%G]=1}
 let t=0;for(const v of ok)t+=v;return cache[key]={ok,q:(G-t)/G}}
const failRate=(n,m,d)=>endings(n*m,d).q;
const possible=(x,n,m)=>{const[,,f='']=/^[-+]?(\d*)\.?(\d*)$/.exec(x);return!!endings(n*m,f.length).ok[f?+f:0]};
const lf=[0];for(let i=1;i<=400;i++)lf[i]=lf[i-1]+Math.log(i);
const lc=(n,r)=>lf[n]-lf[r]-lf[n-r];
// distribution of the number of failures when test i fails with probability p[i]
function pb(p){let P=[1];for(const a of p){const N=new Array(P.length+1).fill(0);P.forEach((v,i)=>{N[i]+=v*(1-a);N[i+1]+=v*a});P=N}return P}
const sum=a=>a.reduce((s,v)=>s+v,0),up=(P,f)=>Math.min(1,sum(P.slice(f))),dn=(P,f)=>Math.min(1,sum(P.slice(0,f+1)));
const bis=(g,a,b)=>{const s=g(a)>0;for(let i=0;i<60;i++){const m=(a+b)/2;(g(m)>0)===s?a=m:b=m}return(a+b)/2};
function calc(tests,c){
 const all=tests.map(t=>({...t,q:failRate(t.n,t.m,t.d)})),inf=all.filter(t=>t.q>0),pass=inf.filter(t=>!t.fail).map(t=>t.q),Q=inf.map(t=>t.q);
 const k=Q.length,f=k-pass.length,o={all,k,f,none:all.filter(t=>!t.q&&!t.fail).length,imp:all.filter(t=>!t.q&&t.fail).length,E:sum(Q),q:k?sum(Q)/k:0};
 if(!k)return o;
 o.oe=f/o.E;o.est=k*o.oe;o.v=sum(Q.map(q=>q*(1-q)));o.pmf=pb(Q);o.pf=dn(o.pmf,f);o.pm=up(o.pmf,f);o.bad=o.pm<=.025;
 // R: h of the passes are hidden errors, averaged over which ones
 let e=[1];for(const q of pass){const N=[...e,0];e.forEach((v,i)=>N[i+1]+=v*(1-q));e=N}
 const L=e.map((v,h)=>Math.log(v)-lc(k,f+h)),mx=Math.max(...L);o.rel=L.map(l=>Math.exp(l-mx));
 const inn=o.rel.map(r=>r>=1/c-1e-12);o.lo=f+inn.indexOf(true);o.hi=f+inn.lastIndexOf(true);
 // exact 95%: distribution of failures when R of the k values, picked at random, are wrong
 const same=Q.every(q=>q===Q[0]);let T;
 if(!same){T=Array.from({length:k+1},()=>new Float64Array(k+1));T[0][0]=1;Q.forEach((q,i)=>{for(let r=i+1;r>0;r--)for(let j=r;j>=0;j--)T[r][j]+=T[r-1][j]*(1-q)+(j?T[r-1][j-1]*q:0)})}
 o.ex=null;for(let R=f;R<=k;R++){const P=same?pb(Array(R).fill(Q[0])):Array.from(T[R].subarray(0,R+1),v=>v/Math.exp(lc(k,R)));if(up(P,f)>.025&&dn(P,f)>.025)o.ex=[o.ex?o.ex[0]:R,R]}
 // lambda
 const ll=l=>(f?f*Math.log(l):0)+sum(pass.map(q=>Math.log1p(-l*q))),sc=l=>f/l-sum(pass.map(q=>q/(1-l*q)));
 o.lm=!f?0:!pass.length||sc(1)>=0?1:bis(sc,1e-9,1);const lm=ll(o.lm||1e-300);
 o.lr=l=>f&&!l?0:Math.exp(ll(l)-lm);const g=l=>o.lr(l)-1/c;
 o.l1=f?bis(g,1e-12,o.lm):0;o.l2=g(1)>=0?1:bis(g,o.lm,1);
 const at=l=>pb(Q.map(q=>q*l));
 o.ci=f&&o.pm<=.025?null:[f?bis(l=>up(at(l),f)-.025,0,1):0,o.pf>.025?1:bis(l=>dn(at(l),f)-.025,0,1)];
 return o}
return{calc,failRate,possible}})();

// 60 random sets of 2 to 15 means, N from 5 to 94, with varying rates, then 10 sets
// of 10 means at N from 85 to 94 of which half are GRIM-inconsistent, which the model
// cannot explain
const fs=require('fs');
let s=7;const R=()=>(s=(s*16807)%2147483647)/2147483647;const out=[];
for(let c=0;c<70;c++){
 const excess=c>=60,k=excess?10:2+Math.floor(R()*14),same=excess||R()<.3,n0=excess?25+c:5+Math.floor(R()*90),T=[];
 for(let i=0;i<k;i++){const n=same?n0:5+Math.floor(R()*90);let x;do{x=(1+R()*5).toFixed(2)}while(excess&&Grim.possible(x,n,1)!==i%2>0);T.push({x,n,m:1,d:2,fail:!Grim.possible(x,n,1)})}
 // replace some GRIM-inconsistent means by possible ones, so that rates vary
 const keep=excess?1:R();
 for(const t of T)if(t.fail&&R()>keep){do{t.x=(1+R()*5).toFixed(2)}while(!Grim.possible(t.x,t.n,1));t.fail=false}
 const r=Grim.calc(T,8);if(!r.k)continue;
 const row=[r.k,r.f,r.E,r.est,r.pf,r.pm,r.lm,r.l1,r.l2,r.lo,r.hi,...(r.ex||['NA','NA']),+r.bad,...(r.ci||['NA','NA'])];
 T.forEach(t=>out.push([c,t.x,t.n,...row].join(',')))}
fs.writeFileSync('models/grim_aggregation_javascript.csv','set,x,n,k,F,E,R_est,p_F_or_fewer,p_F_or_more,lambda_mle,lambda_support_lower,lambda_support_upper,R_support_lower,R_support_upper,R_ci_lower,R_ci_upper,model_rejected,lambda_ci_lower,lambda_ci_upper\n'+out.join('\n')+'\n');
