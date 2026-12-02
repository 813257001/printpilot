import { useState } from "react";
import {
  Activity, Boxes, ChartNoAxesCombined, ChevronDown, CircleHelp,
  ClipboardList, Cloud, Command, Cpu, CreditCard, Factory, Gauge,
  LayoutDashboard, LifeBuoy, Package, Plus, Search, Settings,
  ShoppingBag, Truck, Wifi, Bell, Printer, ArrowUpRight, MoreHorizontal
} from "lucide-react";

const nav = [
  { label: "WORKSPACE", items: [
    ["Overview", LayoutDashboard], ["Orders", ClipboardList], ["Products", Boxes],
    ["Store connections", ShoppingBag]
  ]},
  { label: "PRODUCTION", items: [
    ["Printers", Printer], ["Production queue", Factory], ["Inventory", Package], ["Fulfilment", Truck]
  ]},
  { label: "BUSINESS", items: [
    ["Customers", CreditCard], ["Analytics", ChartNoAxesCombined]
  ]}
];

export default function App() {
  const [active, setActive] = useState("Overview");
  return <div className="app-shell">
    <aside className="sidebar">
      <div className="brand"><div className="brand-mark"><Command size={19}/></div><div><b>PrintPilot</b><span>BUSINESS CONTROL</span></div></div>
      <button className="workspace"><div className="workspace-icon">P</div><div><b>My workspace</b><span>Starter workspace</span></div><ChevronDown size={15}/></button>
      <nav>{nav.map(group => <section key={group.label}><small>{group.label}</small>{group.items.map(([label, Icon]: any) => <button key={label} className={active === label ? "nav-item active" : "nav-item"} onClick={() => setActive(label)}><Icon size={17}/><span>{label}</span></button>)}</section>)}</nav>
      <div className="sidebar-bottom"><button className="nav-item"><Settings size={17}/>Settings</button><button className="nav-item"><CircleHelp size={17}/>Help centre</button><div className="profile"><div className="avatar">PP</div><div><b>PrintPilot owner</b><span>Workspace admin</span></div><MoreHorizontal size={17}/></div></div>
    </aside>
    <main className="main">
      <header className="topbar"><div className="crumb">Workspace <span>/</span> {active}</div><div className="top-actions"><div className="status"><span/>All systems operational</div><button className="icon-btn"><Search size={18}/></button><button className="icon-btn"><Bell size={18}/></button><div className="avatar">PP</div></div></header>
      <div className="content">
        <div className="welcome"><div><div className="eyebrow">TUESDAY, DECEMBER 1, 2026</div><h1>{active === "Overview" ? "Your print business." : active}<br/><em>{active === "Overview" ? "Under control." : "All in one place."}</em></h1><p>Your production workspace is ready. Connect your store and printers to get started.</p></div><button className="primary"><Plus size={17}/> Set up workspace</button></div>
        <div className="notice"><div className="notice-icon"><Wifi size={19}/></div><div><b>Connect your first store or printer</b><span>Bring orders into PrintPilot and manage production from one place.</span></div><button onClick={() => setActive("Store connections")}>Explore connections <ArrowUpRight size={15}/></button></div>
        <div className="section-heading"><div><h2>Workspace overview</h2><p>Your business at a glance</p></div><button className="date-filter">Last 30 days <ChevronDown size={15}/></button></div>
        <div className="metrics">
          {[["Orders today","—",ClipboardList,"Waiting for connection"],["Active printers","0",Printer,"No printers connected"],["In production","0",Factory,"No active jobs"],["Revenue","—",CreditCard,"Connect your store"]].map(([label,value,Icon,foot]: any) => <div className="metric" key={label}><div className="metric-top"><span>{label}</span><Icon size={17}/></div><strong>{value}</strong><small>{foot}</small></div>)}
        </div>
        <div className="lower-grid">
          <section className="panel"><div className="panel-head"><div><h3>Production activity</h3><p>Live job status will appear here</p></div><button className="text-btn">View queue <ArrowUpRight size={14}/></button></div><div className="empty"><div className="empty-icon"><Activity size={23}/></div><b>No production activity yet</b><span>Connect a compatible printer to see jobs and progress.</span><button className="secondary" onClick={() => setActive("Printers")}>Connect a printer</button></div></section>
          <section className="panel"><div className="panel-head"><div><h3>Quick setup</h3><p>Get your workspace running</p></div><span className="progress-label">0 of 3</span></div><div className="setup-row"><div className="setup-icon"><ShoppingBag size={17}/></div><div><b>Connect an online store</b><span>Bring customer orders into PrintPilot</span></div><ArrowUpRight size={16}/></div><div className="setup-row"><div className="setup-icon"><Printer size={17}/></div><div><b>Add your first printer</b><span>Start monitoring production</span></div><ArrowUpRight size={16}/></div><div className="setup-row"><div className="setup-icon"><Boxes size={17}/></div><div><b>Add your products</b><span>Map products to print-ready models</span></div><ArrowUpRight size={16}/></div></section>
        </div>
        <footer><span><Cloud size={14}/> PrintPilot desktop · Preview build</span><span>Made for makers <span className="dot">·</span> v0.1.0</span></footer>
      </div>
    </main>
  </div>;
}