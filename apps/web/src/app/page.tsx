"use client";

import { FormEvent, useEffect, useMemo, useState } from "react";
import { Film, Clapperboard, FolderOpen, Users, Settings, Plus, Search, Bell, ChevronDown, Play, Clock3, Languages, Sparkles, CircleHelp, Menu, X, LogOut, Loader2 } from "lucide-react";
import { getSupabaseBrowserClient } from "@/lib/supabase/client";
import type { Session, User } from "@supabase/supabase-js";

type Workspace = { id: string; name: string; role: string };
type Project = { id: string; title: string; format: string; primary_language: string; status: string; created_at: string; target_duration_seconds: number | null };

const formats: Record<string, string> = { short_film: "Short film", series_episode: "Series episode", feature_film: "Feature film" };
const languages = [["ur","Urdu"],["en","English"],["ar","Arabic"],["pa","Punjabi"],["ps","Pashto"],["hi","Hindi"],["es","Spanish"],["fr","French"],["de","German"],["zh","Chinese"]];

export default function Home() {
  const supabase = getSupabaseBrowserClient();
  const [session, setSession] = useState<Session | null>(null);
  const [user, setUser] = useState<User | null>(null);
  const [authReady, setAuthReady] = useState(false);
  const [authMode, setAuthMode] = useState<"login" | "signup">("signup");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [fullName, setFullName] = useState("");
  const [authMessage, setAuthMessage] = useState("");
  const [busy, setBusy] = useState(false);
  const [workspace, setWorkspace] = useState<Workspace | null>(null);
  const [workspaceName, setWorkspaceName] = useState("");
  const [projects, setProjects] = useState<Project[]>([]);
  const [dataReady, setDataReady] = useState(false);
  const [dataError, setDataError] = useState("");
  const [showCreate, setShowCreate] = useState(false);
  const [mobileNav, setMobileNav] = useState(false);
  const [title, setTitle] = useState("");
  const [format, setFormat] = useState("short_film");
  const [language, setLanguage] = useState("ur");
  const [duration, setDuration] = useState("5");
  const [query, setQuery] = useState("");

  useEffect(() => {
    if (!supabase) { setAuthReady(true); return; }
    let alive = true;
    supabase.auth.getSession().then(({ data }) => {
      if (!alive) return;
      setSession(data.session);
      setUser(data.session?.user ?? null);
      setAuthReady(true);
    });
    const { data: listener } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      setUser(nextSession?.user ?? null);
    });
    return () => { alive = false; listener.subscription.unsubscribe(); };
  }, [supabase]);

  useEffect(() => {
    if (!supabase || !user) {
      setWorkspace(null); setProjects([]); setDataReady(true); return;
    }
    let alive = true;
    async function loadWorkspace() {
      setDataReady(false); setDataError("");
      const { data: profile, error: profileError } = await supabase!
        .from("app_users").select("id").eq("auth_subject", user!.id).maybeSingle();
      if (profileError || !profile) {
        if (alive) { setDataError(profileError?.message ?? "Account profile is being prepared. Please refresh shortly."); setDataReady(true); }
        return;
      }
      const { data: memberships, error } = await supabase!
        .from("workspace_members")
        .select("role, workspaces(id,name)")
        .eq("user_id", profile.id)
        .order("created_at", { ascending: true });
      if (!alive) return;
      if (error) { setDataError(error.message); setDataReady(true); return; }
      const first = memberships?.[0] as unknown as { role: string; workspaces: { id: string; name: string } | null } | undefined;
      if (first?.workspaces) {
        const active = { id: first.workspaces.id, name: first.workspaces.name, role: first.role };
        setWorkspace(active);
        const { data: rows, error: projectError } = await supabase!
          .from("film_projects")
          .select("id,title,format,primary_language,status,created_at,target_duration_seconds")
          .eq("workspace_id", active.id)
          .order("created_at", { ascending: false });
        if (!alive) return;
        if (projectError) setDataError(projectError.message);
        else setProjects((rows ?? []) as Project[]);
      } else {
        setWorkspace(null); setProjects([]);
      }
      if (alive) setDataReady(true);
    }
    void loadWorkspace();
    return () => { alive = false; };
  }, [supabase, user]);

  async function submitAuth(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!supabase) return;
    setBusy(true); setAuthMessage("");
    const result = authMode === "signup"
      ? await supabase.auth.signUp({ email: email.trim(), password, options: { data: { full_name: fullName.trim() }, emailRedirectTo: window.location.origin } })
      : await supabase.auth.signInWithPassword({ email: email.trim(), password });
    setBusy(false);
    if (result.error) { setAuthMessage(result.error.message); return; }
    if (authMode === "signup" && !result.data.session) {
      setAuthMessage("Account request received. Apne email ka confirmation link open karein, phir yahan login karein.");
    } else {
      setAuthMessage("Account authenticated. Aapka workspace load ho raha hai.");
    }
  }

  async function createWorkspace(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!supabase || !user || !workspaceName.trim()) return;
    setBusy(true); setDataError("");
    const { data: profile, error: profileError } = await supabase.from("app_users").select("id").eq("auth_subject", user.id).single();
    if (profileError || !profile) { setBusy(false); setDataError(profileError?.message ?? "Account profile not found."); return; }
    const { data: created, error } = await supabase.from("workspaces").insert({ name: workspaceName.trim(), owner_user_id: profile.id }).select("id,name").single();
    if (error || !created) { setBusy(false); setDataError(error?.message ?? "Workspace create nahi ho saka."); return; }
    const { error: memberError } = await supabase.from("workspace_members").insert({ workspace_id: created.id, user_id: profile.id, role: "owner" });
    if (memberError) {
      await supabase.from("workspaces").delete().eq("id", created.id);
      setBusy(false); setDataError(memberError.message); return;
    }
    const { error: walletError } = await supabase.from("credit_wallets").insert({ workspace_id: created.id, balance: 0 });
    if (walletError) {
      await supabase.from("workspaces").delete().eq("id", created.id);
      setBusy(false); setDataError(walletError.message); return;
    }
    setWorkspace({ id: created.id, name: created.name, role: "owner" });
    setWorkspaceName(""); setBusy(false); setDataReady(true);
  }

  async function createProject(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!supabase || !workspace || !title.trim()) return;
    setBusy(true); setDataError("");
    const { data: profile } = await supabase.from("app_users").select("id").eq("auth_subject", user!.id).single();
    if (!profile) { setBusy(false); setDataError("Account profile not found."); return; }
    const { data, error } = await supabase.from("film_projects").insert({
      workspace_id: workspace.id,
      created_by: profile.id,
      title: title.trim(),
      format,
      primary_language: language,
      target_duration_seconds: Number(duration) * 60,
      aspect_ratio: "16:9",
    }).select("id,title,format,primary_language,status,created_at,target_duration_seconds").single();
    setBusy(false);
    if (error) { setDataError(error.message); return; }
    setProjects(current => [data as Project, ...current]);
    setTitle(""); setShowCreate(false);
  }

  async function signOut() {
    if (!supabase) return;
    await supabase.auth.signOut();
    setWorkspace(null); setProjects([]); setAuthMessage("");
  }

  const filtered = useMemo(() => projects.filter(p => p.title.toLowerCase().includes(query.toLowerCase())), [projects, query]);

  if (!supabase) return <main className="auth-shell"><div className="auth-card"><div className="brand-mark"><Clapperboard size={21}/></div><h1>Connect your studio</h1><p>Supabase public environment variables missing hain. Deployment environment mein NEXT_PUBLIC_SUPABASE_URL aur NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY set karein.</p></div></main>;
  if (!authReady) return <main className="auth-shell"><Loader2 className="spin" size={28}/><p>AdGenius AI load ho raha hai…</p></main>;
  if (!user) return (
    <main className="auth-shell">
      <div className="auth-card">
        <div className="auth-brand"><div className="brand-mark"><Clapperboard size={21}/></div><div><strong>ADGENIUS</strong><span>AI FILM STUDIO</span></div></div>
        <div className="eyebrow">YOUR CREATIVE SPACE</div>
        <h1>{authMode === "signup" ? "Create your studio account" : "Welcome back"}</h1>
        <p className="auth-subtitle">Apni stories, characters aur film projects ek secure workspace mein manage karein.</p>
        <div className="auth-tabs"><button className={authMode === "signup" ? "selected" : ""} onClick={() => {setAuthMode("signup");setAuthMessage("");}}>Create account</button><button className={authMode === "login" ? "selected" : ""} onClick={() => {setAuthMode("login");setAuthMessage("");}}>Log in</button></div>
        <form onSubmit={submitAuth}>
          {authMode === "signup" && <label>Full name<input required value={fullName} onChange={e=>setFullName(e.target.value)} placeholder="Your name"/></label>}
          <label>Email address<input required type="email" autoComplete="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="you@example.com"/></label>
          <label>Password<input required type="password" minLength={8} autoComplete={authMode === "signup" ? "new-password" : "current-password"} value={password} onChange={e=>setPassword(e.target.value)} placeholder="At least 8 characters"/></label>
          <button className="primary-button auth-submit" disabled={busy} type="submit">{busy ? <Loader2 className="spin" size={16}/> : null}{authMode === "signup" ? "Create account" : "Log in"}</button>
        </form>
        {authMessage && <div className="auth-message">{authMessage}</div>}
        <small className="auth-footnote">Email confirmation settings aapke Supabase Auth project se control hoti hain.</small>
      </div>
    </main>
  );

  if (!dataReady) return <main className="auth-shell"><Loader2 className="spin" size={28}/><p>Aapka workspace load ho raha hai…</p></main>;

  if (!workspace) return (
    <main className="auth-shell">
      <div className="auth-card">
        <div className="auth-brand"><div className="brand-mark"><Clapperboard size={21}/></div><div><strong>ADGENIUS</strong><span>AI FILM STUDIO</span></div></div>
        <div className="eyebrow">FIRST-TIME SETUP</div>
        <h1>Set up your company or studio</h1>
        <p className="auth-subtitle">Aapka account ready hai. Film projects shuru karne se pehle apni company ya personal studio ka naam set karein.</p>
        <form onSubmit={createWorkspace}>
          <label>Company / studio name<input required minLength={2} maxLength={100} value={workspaceName} onChange={e=>setWorkspaceName(e.target.value)} placeholder="e.g. Haseeb Films"/></label>
          <button className="primary-button auth-submit" disabled={busy} type="submit">{busy ? <Loader2 className="spin" size={16}/> : <Plus size={16}/>} Create workspace</button>
        </form>
        {dataError && <div className="auth-message error">{dataError}</div>}
        <button className="text-button" onClick={signOut}>Log out</button>
      </div>
    </main>
  );

  return (
    <main className="shell">
      <aside className={mobileNav ? "sidebar open" : "sidebar"}>
        <div className="brand"><div className="brand-mark"><Clapperboard size={21}/></div><div><strong>ADGENIUS</strong><span>AI FILM STUDIO</span></div><button className="mobile-close" onClick={() => setMobileNav(false)} aria-label="Close menu"><X size={18}/></button></div>
        <div className="workspace"><div className="workspace-avatar">A</div><div><strong>{workspace.name}</strong><span>Free workspace</span></div><ChevronDown size={15}/></div>
        <div className="nav-label">WORKSPACE</div>
        <nav><a className="active"><Clapperboard size={17}/> Film Studio</a><a><FolderOpen size={17}/> My Projects</a><a><Users size={17}/> Characters</a></nav>
        <div className="nav-label tools-label">YOUR TOOLS</div>
        <nav><a><Sparkles size={17}/> Model Research</a><a><Languages size={17}/> Languages</a></nav>
        <div className="sidebar-bottom"><a><Settings size={17}/> Settings</a><a><CircleHelp size={17}/> Help center</a><div className="profile"><div className="profile-avatar">AI</div><div><strong>{user.email}</strong><span>Authenticated account</span></div><button className="icon-button" onClick={signOut} aria-label="Log out"><LogOut size={16}/></button></div></div>
      </aside>
      {mobileNav && <button className="scrim" onClick={() => setMobileNav(false)} aria-label="Close navigation"/>}
      <section className="main-panel">
        <header className="topbar"><button className="menu-button" onClick={() => setMobileNav(true)} aria-label="Open menu"><Menu size={20}/></button><div className="breadcrumb">Workspace <span>/</span> <b>Film Studio</b></div><div className="top-actions"><div className="status-pill"><i/> Model development</div><button className="icon-button" aria-label="Notifications"><Bell size={18}/></button><div className="top-avatar">AI</div></div></header>
        <div className="content">
          <section className="welcome"><div><div className="eyebrow"><span/> YOUR CREATIVE SPACE</div><h1>Bring your stories<br/><em>to the screen.</em></h1><p>Plan your film, shape your characters, and build every scene in one workspace.</p><button className="primary-button" onClick={() => setShowCreate(true)}><Plus size={17}/> Create a film project</button></div><div className="hero-art" aria-hidden="true"><div className="orb orb-one"/><div className="orb orb-two"/><div className="film-frame"><div className="frame-sky"/><div className="frame-mountain"/><div className="frame-sun"/><div className="frame-caption">YOUR NEXT STORY STARTS HERE</div><div className="frame-play"><Play size={18} fill="currentColor"/></div></div><div className="hero-tag"><Sparkles size={14}/> ORIGINAL FILMMAKING</div></div></section>
          <section className="stats"><div className="stat"><span>FILM PROJECTS</span><strong>{projects.length.toString().padStart(2,"0")}</strong><small>Saved in your workspace</small></div><div className="stat"><span>PRODUCTION FORMAT</span><strong>3 <small>formats</small></strong><small>Short film · Episode · Feature</small></div><div className="stat"><span>LANGUAGE TARGETS</span><strong>10</strong><small>Multilingual-ready workspace</small></div><div className="stat"><span>VIDEO MODEL</span><strong className="research">In research</strong><small>Original model · From scratch</small></div></section>
          <section className="projects-section"><div className="section-heading"><div><div className="eyebrow">YOUR WORK</div><h2>Film projects</h2><p>Your productions, all in one place.</p></div><button className="outline-button" onClick={() => setShowCreate(true)}><Plus size={16}/> New project</button></div>
            <div className="project-toolbar"><div className="search"><Search size={16}/><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Search projects"/></div><span>{filtered.length} projects</span></div>
            {dataError && <div className="auth-message error">{dataError}</div>}
            {filtered.length === 0 ? <div className="empty-state"><div className="empty-icon"><Film size={25}/></div><h3>{query ? "No matching projects" : "Your first film starts here"}</h3><p>{query ? "Try another project name." : "Create a project to organize its script, characters, scenes and shots. Your workspace is empty until you add your own work."}</p>{!query && <button className="outline-button" onClick={() => setShowCreate(true)}><Plus size={16}/> Create your first project</button>}</div> : <div className="project-grid">{filtered.map(p => <article className="project-card" key={p.id}><div className="project-thumb"><Film size={26}/><span>{(formats[p.format] ?? p.format).toUpperCase()}</span></div><div className="project-info"><h3>{p.title}</h3><div className="project-meta">{p.primary_language.toUpperCase()} · {p.target_duration_seconds ? Math.round(p.target_duration_seconds / 60) + " min" : "Duration not set"} · {p.status}</div><small><Clock3 size={13}/> Created {new Date(p.created_at).toLocaleDateString()}</small></div></article>)}</div>}
          </section>
          <section className="model-notice"><div className="notice-icon"><Sparkles size={18}/></div><div><strong>AdGenius Video Model — Research in progress</strong><p>Video generation is not available yet. This studio will only show generated media after our original model is trained and validated. No external generative AI APIs or pretrained generative models are connected.</p></div><span className="notice-badge">NOT LIVE</span></section>
          <footer>ADGENIUS AI <span>·</span> Built for stories without borders.</footer>
        </div>
      </section>
      {showCreate && <div className="modal-backdrop" role="presentation" onMouseDown={e => { if (e.target === e.currentTarget) setShowCreate(false); }}><form className="modal" onSubmit={createProject}><div className="modal-head"><div><div className="eyebrow">NEW PRODUCTION</div><h2>Create a film project</h2></div><button type="button" className="icon-button" onClick={() => setShowCreate(false)} aria-label="Close"><X size={18}/></button></div><label>Project title<input required autoFocus value={title} onChange={e => setTitle(e.target.value)} placeholder="e.g. The Last Journey"/></label><div className="form-row"><label>Format<select value={format} onChange={e => setFormat(e.target.value)}><option value="short_film">Short film</option><option value="series_episode">Series episode</option><option value="feature_film">Feature film</option></select></label><label>Primary language<select value={language} onChange={e => setLanguage(e.target.value)}>{languages.map(([code,name])=><option key={code} value={code}>{name}</option>)}</select></label></div><label>Target duration (minutes)<input required type="number" min="1" max="180" value={duration} onChange={e => setDuration(e.target.value)}/></label><div className="modal-note">Project aapke AdGenius AI Supabase database mein save hoga. Video generation abhi available nahi.</div><div className="modal-actions"><button type="button" className="outline-button" onClick={() => setShowCreate(false)}>Cancel</button><button className="primary-button" type="submit" disabled={busy}>{busy ? <Loader2 className="spin" size={16}/> : <Plus size={16}/>} Create project</button></div></form></div>}
    </main>
  );
}
