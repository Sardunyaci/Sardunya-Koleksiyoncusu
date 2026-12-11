import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
const origin = "https://sardunyaci.github.io";
const headers = {"Access-Control-Allow-Origin":origin,"Access-Control-Allow-Headers":"authorization, apikey, content-type, x-client-info","Access-Control-Allow-Methods":"POST, OPTIONS","Content-Type":"application/json","Cache-Control":"no-store"};
const reply = (status:number, body:object) => new Response(JSON.stringify(body),{status,headers});
Deno.serve(async (req) => {
  if(req.method==="OPTIONS") return new Response(null,{status:204,headers});
  if(req.method!=="POST") return reply(405,{error:"Method not allowed"});
  try {
    const auth=req.headers.get("Authorization") || "";
    if(!auth.startsWith("Bearer ")) return reply(401,{error:"Login required"});
    const db=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_ANON_KEY")!,{global:{headers:{Authorization:auth}},auth:{persistSession:false}});
    const {data:{user},error}=await db.auth.getUser(auth.slice(7));
    if(error||!user) return reply(401,{error:"Invalid session"});
    const {data:profile,error:profileError}=await db.from("profiles").select("role").eq("id",user.id).single();
    if(profileError||profile?.role!=="admin"||user.id!=="6169c3cd-f393-4182-81f1-579a9a7cdb11") return reply(403,{error:"Administrator required"});
    const token=Deno.env.get("BACKUP_GITHUB_TOKEN");
    if(!token) return reply(503,{error:"Backup authorization unavailable"});
    // Fail closed until recovery key and workflow are independently verified.
    if(Deno.env.get("BACKUP_READY")!=="true") return reply(503,{error:"Backup recovery verification pending"});
    const response=await fetch("https://api.github.com/repos/Sardunyaci/Sardunya-Koleksiyoncusu/actions/workflows/sardunya-backup.yml/dispatches",{method:"POST",headers:{Authorization:"Bearer "+token,Accept:"application/vnd.github+json","X-GitHub-Api-Version":"2022-11-28","Content-Type":"application/json"},body:JSON.stringify({ref:"repair-catalog-2026-12-01"})});
    if(!response.ok) return reply(502,{error:"Backup request rejected",status:response.status});
    return reply(202,{message:"Backup requested; archive not yet created"});
  } catch {return reply(500,{error:"Backup request failed"});}
});
