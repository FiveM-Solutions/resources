import{g as n,h as $,r as i,u as v,j as s,C as j,n as b,o as f,p as g,q as k,l,v as E,k as d,m as z,s as S,f as y}from"./locales-C4h6MoUr.js";import{S as L,E as P,j as H,k as B,l as J}from"./empty-TG6V3nGW.js";import{af as _,ag as R}from"./main-B1aWsdou.js";import{H as C,I as T}from"./checkbox-DfQShFzE.js";import{I as A}from"./IconArrowRight-DrktyeIk.js";/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const D=[["path",{d:"M12.4 3a5.34 5.34 0 0 1 4.906 3.239a5.333 5.333 0 0 1 -1.195 10.6a4.26 4.26 0 0 1 -5.28 1.863l-3.831 2.298v-3.134a2.668 2.668 0 0 1 -1.795 -3.773a4.8 4.8 0 0 1 2.908 -8.933a5.33 5.33 0 0 1 4.287 -2.16",key:"svg-0"}]],V=n("outline","bubble","Bubble",D);/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const O=[["path",{d:"M12.5 21h-6.5a2 2 0 0 1 -2 -2v-12a2 2 0 0 1 2 -2h12a2 2 0 0 1 2 2v8",key:"svg-0"}],["path",{d:"M16 3v4",key:"svg-1"}],["path",{d:"M8 3v4",key:"svg-2"}],["path",{d:"M4 11h16",key:"svg-3"}],["path",{d:"M16 19h6",key:"svg-4"}]],q=n("outline","calendar-minus","CalendarMinus",O);/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const F=[["path",{d:"M12 3c1.918 0 3.52 1.35 3.91 3.151a4 4 0 0 1 2.09 7.723l0 7.126h-12v-7.126a4 4 0 1 1 2.092 -7.723a4 4 0 0 1 3.908 -3.151z",key:"svg-0"}],["path",{d:"M6.161 17.009l11.839 -.009",key:"svg-1"}]],X=n("outline","chef-hat","ChefHat",F);/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const G=[["path",{d:"M12 12m-9 0a9 9 0 1 0 18 0a9 9 0 1 0 -18 0",key:"svg-0"}],["path",{d:"M14.8 9a2 2 0 0 0 -1.8 -1h-2a2 2 0 1 0 0 4h2a2 2 0 1 1 0 4h-2a2 2 0 0 1 -1.8 -1",key:"svg-1"}],["path",{d:"M12 7v10",key:"svg-2"}]],K=n("outline","coin","Coin",G);/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const Q=[["path",{d:"M15 21h-9a3 3 0 0 1 -3 -3v-1h10v2a2 2 0 0 0 4 0v-14a2 2 0 1 1 2 2h-2m2 -4h-11a3 3 0 0 0 -3 3v11",key:"svg-0"}],["path",{d:"M9 7l4 0",key:"svg-1"}],["path",{d:"M9 11l4 0",key:"svg-2"}]],U=n("outline","license","License",Q);/**
 * @license @tabler/icons-react v3.34.1 - MIT
 *
 * This source code is licensed under the MIT license.
 * See the LICENSE file in the root directory of this source tree.
 */const W=[["path",{d:"M2 9a10 10 0 1 0 20 0",key:"svg-0"}],["path",{d:"M12 19a10 10 0 0 1 10 -10",key:"svg-1"}],["path",{d:"M2 9a10 10 0 0 1 10 10",key:"svg-2"}],["path",{d:"M12 4a9.7 9.7 0 0 1 2.99 7.5",key:"svg-3"}],["path",{d:"M9.01 11.5a9.7 9.7 0 0 1 2.99 -7.5",key:"svg-4"}]],Y=n("outline","plant-2","Plant2",W),Z={bubbles:V,shirt:R,chef:X,plates:U,garden:Y,carwash:z},ss=a=>a.stops&&a.stops>1?`$${a.payment} × ${a.stops} = $${a.payment*a.stops}`:`$${a.payment}`,h=({icon:a,label:c,value:r})=>s.jsxs("div",{className:"flex items-center justify-between gap-3",children:[s.jsxs("span",{className:"flex shrink-0 items-center gap-1.5 text-muted-foreground [&_svg]:size-3.5",children:[a,c]}),s.jsx("span",{className:"min-w-0 truncate font-medium",children:r})]}),cs=()=>{const a=$(),[c,r]=i.useState(!1),[p,N]=i.useState({jobs:[]}),[m,u]=i.useState({});v("setVisiblePrisonJobs",e=>r(e)),v("setPrisonJobsData",e=>{N(e);const o={};for(const t of e.jobs)t.onCooldown&&t.cooldownLeft&&(o[t.id]=t.cooldownLeft);u(o)}),i.useEffect(()=>{if(!c)return;const e=setInterval(()=>{u(o=>{const t={};for(const[w,x]of Object.entries(o))x>1&&(t[w]=x-1);return t})},1e3);return()=>clearInterval(e)},[c]);const M=()=>{y("prison/jobs/close")},I=e=>{e.locked||m[e.id]||y("prison/jobs/complete",{jobId:e.id})};return s.jsx(L,{show:c,children:s.jsxs(j,{className:"pointer-events-auto max-h-[min(46rem,94vh)] w-[60rem] max-w-full has-data-[slot=card-footer]:pb-(--card-spacing)",children:[s.jsxs(b,{children:[s.jsx(f,{children:a("pjobs_title")}),s.jsx(g,{children:a("pjobs_subtitle")}),s.jsx(k,{children:s.jsx(l,{variant:"ghost",size:"icon-sm","aria-label":"Close",onClick:M,children:s.jsx(E,{})})})]}),p.jobs.length===0?s.jsx(d,{children:s.jsx(P,{children:s.jsxs(H,{children:[s.jsx(B,{variant:"icon",children:s.jsx(_,{})}),s.jsx(J,{children:a("pjobs_none")})]})})}):s.jsx(d,{className:"min-h-0 overflow-y-auto px-3",children:s.jsx("div",{className:"grid grid-cols-3 gap-3 p-1",children:p.jobs.map(e=>{const o=m[e.id]||0,t=Z[e.icon||""]||_;return s.jsxs(j,{size:"sm",className:"min-w-0",children:[s.jsxs(b,{children:[s.jsx(f,{className:"truncate",children:e.label}),s.jsx(g,{className:"line-clamp-2",children:e.description}),s.jsx(k,{children:s.jsx(t,{className:"size-4 text-muted-foreground"})})]}),s.jsxs(d,{className:"flex flex-col gap-1.5 text-xs",children:[s.jsx(h,{icon:s.jsx(K,{}),label:a("pjobs_pay"),value:ss(e)}),s.jsx(h,{icon:s.jsx(q,{}),label:a("pjobs_sentence"),value:a("pjobs_reduction",e.timeReduction)}),s.jsx(h,{icon:s.jsx(C,{}),label:a("pjobs_cooldown"),value:`${e.duration}s`})]}),s.jsx(S,{className:"mt-auto",children:e.locked?s.jsxs(l,{size:"sm",variant:"outline",disabled:!0,className:"w-full",children:[s.jsx(T,{}),a("pjobs_locked")]}):o>0?s.jsxs(l,{size:"sm",variant:"outline",disabled:!0,className:"w-full",children:[s.jsx(C,{}),a("pjobs_ready_in",o)]}):s.jsxs(l,{size:"sm",className:"w-full",onClick:()=>I(e),children:[a("pjobs_start"),s.jsx(A,{})]})})]},e.id)})})})]})})};export{cs as default};
