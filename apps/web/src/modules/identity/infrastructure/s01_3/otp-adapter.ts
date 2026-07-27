import "server-only";
import { createHash, randomBytes } from "node:crypto";
const hash = (value: string) => createHash("sha256").update(value).digest("hex");
function config() { const url=process.env.SUPABASE_URL; const key=process.env.SUPABASE_SERVICE_ROLE_KEY; if(!url||!key) throw new Error("OTP_ADAPTER_NOT_CONFIGURED"); return {url:`${url.replace(/\/$/,"")}/rest/v1/rpc`,key}; }
async function rpc(name:string, body:Record<string,string>) { const {url,key}=config(); const response=await fetch(`${url}/${name}`,{method:"POST",headers:{apikey:key,Authorization:`Bearer ${key}`,"Content-Type":"application/json"},body:JSON.stringify(body),cache:"no-store"}); if(!response.ok)throw new Error(`OTP_RPC_${response.status}`); return await response.json() as string; }
export async function issueReservedOtp(email:string) { const nonce=randomBytes(32).toString("hex"); const code=String(Math.floor(Math.random()*1_000_000)).padStart(6,"0"); await rpc("reserve_course_otp",{p_email:email,p_nonce_hash:hash(nonce)}); const outcome=await rpc("issue_course_otp",{p_email:email,p_otp_hash:hash(code),p_nonce_hash:hash(nonce)}); return {outcome,code}; }
export async function verifyReservedOtp(email:string,code:string) { return rpc("verify_course_otp",{p_email:email,p_otp_hash:hash(code)}); }
