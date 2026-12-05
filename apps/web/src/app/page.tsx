"use client";

import { useMemo, useState } from "react";
import { Film, Clapperboard, FolderOpen, Users, Settings, Plus, Search, Bell, ChevronDown, Play, Clock3, Languages, Sparkles, CircleHelp, Menu, X } from "lucide-react";

type Project = { id: number; title: string; format: string; language: string; status: string; updated: string; duration: string };

const initialProjects: Project[] = [];

export default function Home() {
  const [projects, setProjects] = useState(initialProjects);
  const [showCreate, setShowCreate] = useState(false);
  const [mobileNav, setMobileNav] = useState(false);
  const [title, setTitle] = useState("");
  const [format, setFormat] = useState("short_film");
  const [language, setLanguage] = useState("ur");
  const [duration, setDuration] = useState("5");
  const [query, setQuery] = useState("");
  const filtered = useMemo(() => projects.filter(p => p.title.toLowerCase().includes(query.toLowerCase())), [projects, query]);

  function createProject(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    if (!title.trim()) return;
    setProjects(current => [{ id: Date.now(), title: title.trim(), format, language, status: "Planning", updated: "Just now", duration: duration + " min" }, ...current]);
    setTitle(""); setShowCreate(false);
  }

  return (
    <main className="shell">
      <aside className={mobileNav ? "sidebar open" : "sidebar"}>
        <div className="brand"><div className="brand-mark"><Clapperboard size={21}/></div><div><strong>ADGENIUS</strong><span>AI FILM STUDIO</span></div><button className="mobile-close" onClick={() => setMobileNav(false)} aria-label="Close menu"><X size={18}/></button></div>
        <div className="workspace"><div className="workspace-avatar">A</div><div><strong>Personal workspace</strong><span>Free workspace</span></div><ChevronDown size={15}/></div>
        <div className="nav-label">WORKSPACE</div>
        <nav><a className="active"><Clapperboard size={17}/> Film Studio</a><a><FolderOpen size={17}/> My Projects</a><a><Users size={17}/> Characters</a></nav>
        <div className="nav-label tools-label">YOUR TOOLS</div>
        <nav><a><Sparkles size={17}/> Model Research</a><a><Languages size={17}/> Languages</a></nav>
        <div className="sidebar-bottom"><a><Settings size={17}/> Settings</a><a><CircleHelp size={17}/> Help center</a><div className="profile"><div className="profile-avatar">HR</div><div><strong>Creator account</strong><span>Authentication not connected</span></div></div></div>
      </aside>
      {mobileNav && <button className="scrim" onClick={() => setMobileNav(false)} aria-label="Close navigation"/>}
      <section className="main-panel">
        <header className="topbar"><button className="menu-button" onClick={() => setMobileNav(true)} aria-label="Open menu"><Menu size={20}/></button><div className="breadcrumb">Workspace <span>/</span> <b>Film Studio</b></div><div className="top-actions"><div className="status-pill"><i/> Model development</div><button className="icon-button" aria-label="Notifications"><Bell size={18}/></button><div className="top-avatar">HR</div></div></header>
        <div className="content">
          <section className="welcome"><div><div className="eyebrow"><span/> YOUR CREATIVE SPACE</div><h1>Bring your stories<br/><em>to the screen.</em></h1><p>Plan your film, shape your characters, and build every scene in one workspace.</p><button className="primary-button" onClick={() => setShowCreate(true)}><Plus size={17}/> Create a film project</button></div><div className="hero-art" aria-hidden="true"><div className="orb orb-one"/><div className="orb orb-two"/><div className="film-frame"><div className="frame-sky"/><div className="frame-mountain"/><div className="frame-sun"/><div className="frame-caption">YOUR NEXT STORY STARTS HERE</div><div className="frame-play"><Play size={18} fill="currentColor"/></div></div><div className="hero-tag"><Sparkles size={14}/> ORIGINAL FILMMAKING</div></div></section>
          <section className="stats"><div className="stat"><span>FILM PROJECTS</span><strong>{projects.length.toString().padStart(2,"0")}</strong><small>Created in this workspace</small></div><div className="stat"><span>PRODUCTION FORMAT</span><strong>3 <small>formats</small></strong><small>Short film · Episode · Feature</small></div><div className="stat"><span>LANGUAGE TARGETS</span><strong>10</strong><small>Multilingual-ready workspace</small></div><div className="stat"><span>VIDEO MODEL</span><strong className="research">In research</strong><small>Original model · From scratch</small></div></section>
          <section className="projects-section"><div className="section-heading"><div><div className="eyebrow">YOUR WORK</div><h2>Film projects</h2><p>Your productions, all in one place.</p></div><button className="outline-button" onClick={() => setShowCreate(true)}><Plus size={16}/> New project</button></div>
            <div className="project-toolbar"><div className="search"><Search size={16}/><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Search projects"/></div><span>{filtered.length} projects</span></div>
            {filtered.length === 0 ? <div className="empty-state"><div className="empty-icon"><Film size={25}/></div><h3>{query ? "No matching projects" : "Your first film starts here"}</h3><p>{query ? "Try another project name." : "Create a project to organize its script, characters, scenes and shots. Your workspace is empty until you add your own work."}</p>{!query && <button className="outline-button" onClick={() => setShowCreate(true)}><Plus size={16}/> Create your first project</button>}</div> : <div className="project-grid">{filtered.map(p => <article className="project-card" key={p.id}><div className="project-thumb"><Film size={26}/><span>{p.format.replace("_"," ").toUpperCase()}</span></div><div className="project-info"><h3>{p.title}</h3><div className="project-meta">{p.language.toUpperCase()} · {p.duration} · {p.status}</div><small><Clock3 size={13}/> Updated {p.updated}</small></div></article>)}</div>}
          </section>
          <section className="model-notice"><div className="notice-icon"><Sparkles size={18}/></div><div><strong>AdGenius Video Model — Research in progress</strong><p>Video generation is not available yet. This studio will only show generated media after our original model is trained and validated. No external generative AI APIs or pretrained generative models are connected.</p></div><span className="notice-badge">NOT LIVE</span></section>
          <footer>ADGENIUS AI <span>·</span> Built for stories without borders.</footer>
        </div>
      </section>
      {showCreate && <div className="modal-backdrop" role="presentation" onMouseDown={e => { if (e.target === e.currentTarget) setShowCreate(false); }}><form className="modal" onSubmit={createProject}><div className="modal-head"><div><div className="eyebrow">NEW PRODUCTION</div><h2>Create a film project</h2></div><button type="button" className="icon-button" onClick={() => setShowCreate(false)} aria-label="Close"><X size={18}/></button></div><label>Project title<input required autoFocus value={title} onChange={e => setTitle(e.target.value)} placeholder="e.g. The Last Journey"/></label><div className="form-row"><label>Format<select value={format} onChange={e => setFormat(e.target.value)}><option value="short_film">Short film</option><option value="series_episode">Series episode</option><option value="feature_film">Feature film</option></select></label><label>Primary language<select value={language} onChange={e => setLanguage(e.target.value)}><option value="ur">Urdu</option><option value="en">English</option><option value="ar">Arabic</option><option value="pa">Punjabi</option><option value="ps">Pashto</option><option value="hi">Hindi</option><option value="es">Spanish</option><option value="fr">French</option><option value="de">German</option><option value="zh">Chinese</option></select></label></div><label>Target duration (minutes)<input type="number" min="1" max="180" value={duration} onChange={e => setDuration(e.target.value)}/></label><div className="modal-note">This creates a local draft in this browser session. Account and database sync are not connected yet.</div><div className="modal-actions"><button type="button" className="outline-button" onClick={() => setShowCreate(false)}>Cancel</button><button className="primary-button" type="submit"><Plus size={16}/> Create project</button></div></form></div>}
    </main>
  );
}
