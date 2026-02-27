import { Button } from "@/components/ui/Button";
import { Search, MapPin, Briefcase, TrendingUp, ShieldCheck, Zap } from "lucide-react";

export default function Home() {
  const categories = [
    { name: "Railways", icon: Zap, count: "1,240+" },
    { name: "Banking", icon: ShieldCheck, count: "850+" },
    { name: "SSC / UPSC", icon: Briefcase, count: "420+" },
    { name: "Teaching", icon: TrendingUp, count: "1,100+" },
    { name: "Defense", icon: ShieldCheck, count: "300+" },
    { name: "Civil Services", icon: TrendingUp, count: "150+" },
  ];

  const recentJobs = [
    { title: "Assistant Section Officer", dept: "Central Secretariat Service", location: "New Delhi", date: "2 days ago" },
    { title: "Probationary Officer", dept: "State Bank of India", location: "Pan India", date: "Today" },
    { title: "Junior Engineer", dept: "Indian Railways", location: "Multiple Units", date: "Yesterday" },
  ];

  return (
    <div className="flex flex-col w-full">
      {/* Hero Section */}
      <section className="gov-gradient py-20 lg:py-28 text-white relative overflow-hidden">
        <div className="absolute inset-0 opacity-10 bg-[url('https://www.transparenttextures.com/patterns/cubes.png')] pointer-events-none"></div>
        <div className="container mx-auto px-4 relative z-10 text-center">
          <h1 className="text-4xl lg:text-6xl font-extrabold mb-6 tracking-tight">
            Unlock Your Career in <br />
            <span className="text-gov-accent-saffron">Government Services</span>
          </h1>
          <p className="text-lg lg:text-xl mb-10 text-gov-blue-50/90 max-w-2xl mx-auto">
            Browse and apply for thousands of vacancies across Indian Government departments. A unified, secure, and transparent recruitment platform.
          </p>

          <div className="max-w-4xl mx-auto glass p-2 rounded-xl flex flex-col md:flex-row gap-2 shadow-2xl transition-all duration-300 hover:shadow-gov-blue-900/40">
            <div className="flex-1 flex items-center bg-white rounded-lg px-4 border border-gov-blue-100 transition-focus-within focus-within:ring-2 focus-within:ring-gov-accent-blue/20">
              <Search className="h-5 w-5 text-gov-blue-200 mr-2" />
              <input
                type="text"
                placeholder="Job title, keywords, or department"
                className="w-full h-12 text-gov-blue-800 outline-none text-sm font-medium placeholder:text-gov-blue-200"
              />
            </div>
            <div className="flex-1 flex items-center bg-white rounded-lg px-4 border border-gov-blue-100 transition-focus-within focus-within:ring-2 focus-within:ring-gov-accent-blue/20">
              <MapPin className="h-5 w-5 text-gov-blue-200 mr-2" />
              <input
                type="text"
                placeholder="Location (e.g. New Delhi)"
                className="w-full h-12 text-gov-blue-800 outline-none text-sm font-medium placeholder:text-gov-blue-200"
              />
            </div>
            <Button size="lg" className="h-12 px-10 font-bold uppercase tracking-wide bg-gov-accent-blue border-none hover:bg-gov-blue-900 transition-all duration-300">
              Find Jobs
            </Button>
          </div>

          <p className="mt-6 text-sm text-gov-blue-100 font-medium">
            Popular: Railway Recruitment, IBPS Clerk, SSC CGL 2026
          </p>
        </div>
      </section>

      {/* Categories */}
      <section className="py-20 bg-white">
        <div className="container mx-auto px-4">
          <div className="flex justify-between items-end mb-12">
            <div>
              <h2 className="text-3xl font-bold text-gov-blue-800 mb-2">Browse by Category</h2>
              <p className="text-muted-foreground">Find opportunities that match your expertise</p>
            </div>
            <Button variant="outline" className="hidden sm:flex border-gov-blue-200 text-gov-blue-600 hover:bg-gov-blue-50 transition-colors">
              View All Categories
            </Button>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
            {categories.map((cat, i) => (
              <div key={i} className="group p-6 rounded-2xl border border-gov-blue-50 bg-white shadow-sm hover:shadow-xl hover:border-gov-blue-200 transition-all duration-300 transform hover:-translate-y-1 cursor-pointer">
                <div className="flex items-center gap-4">
                  <div className="p-3 rounded-lg bg-gov-blue-50 text-gov-blue-600 group-hover:bg-gov-accent-blue group-hover:text-white transition-all duration-300 shadow-inner">
                    <cat.icon className="h-6 w-6" />
                  </div>
                  <div>
                    <h3 className="font-bold text-gov-blue-800 mb-1">{cat.name}</h3>
                    <p className="text-sm text-muted-foreground font-medium">{cat.count} Active Vacancies</p>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Latest Jobs Section */}
      <section className="py-20 bg-gov-blue-50/50">
        <div className="container mx-auto px-4">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-bold text-gov-blue-800 mb-4">Latest Job Notifications</h2>
            <p className="text-muted-foreground max-w-2xl mx-auto">
              Real-time updates from government departments across the country. Never miss an opportunity.
            </p>
          </div>

          <div className="space-y-4 max-w-4xl mx-auto">
            {recentJobs.map((job, i) => (
              <div key={i} className="bg-white p-5 rounded-xl border border-gov-blue-100 flex flex-col md:flex-row md:items-center justify-between shadow-sm hover:shadow-md transition-all duration-300 hover:border-gov-accent-saffron/30">
                <div className="flex items-start gap-4 mb-4 md:mb-0">
                  <div className="h-10 w-10 bg-gov-blue-50 rounded-full flex items-center justify-center text-gov-blue-600 shrink-0 border border-gov-blue-100 font-bold text-xs">
                    NEW
                  </div>
                  <div>
                    <h3 className="font-bold text-gov-blue-800">{job.title}</h3>
                    <p className="text-sm text-muted-foreground font-medium">{job.dept} • {job.location}</p>
                  </div>
                </div>
                <div className="flex items-center gap-6">
                  <span className="text-xs font-semibold text-gov-blue-200 uppercase tracking-tighter self-center">{job.date}</span>
                  <Button variant="secondary" size="sm" className="font-bold px-6 border border-gov-blue-100 hover:bg-gov-blue-100 transition-colors">Details</Button>
                </div>
              </div>
            ))}
          </div>

          <div className="mt-12 text-center">
            <Button size="lg" className="px-12 font-bold shadow-lg hover:shadow-gov-blue-200/50 transition-all duration-300">View All Jobs</Button>
          </div>
        </div>
      </section>

      {/* Trust Banner */}
      <section className="py-16 border-y bg-white">
        <div className="container mx-auto px-4">
          <div className="flex flex-wrap justify-center items-center gap-12 lg:gap-24 opacity-60 grayscale hover:grayscale-0 transition-all duration-1000">
            <div className="text-center">
              <h4 className="font-black text-2xl text-gov-blue-800">1.2M+</h4>
              <p className="text-xs font-bold text-muted-foreground uppercase tracking-widest mt-1">Daily Users</p>
            </div>
            <div className="text-center">
              <h4 className="font-black text-2xl text-gov-blue-800">45K+</h4>
              <p className="text-xs font-bold text-muted-foreground uppercase tracking-widest mt-1">Active Vacancies</p>
            </div>
            <div className="text-center">
              <h4 className="font-black text-2xl text-gov-blue-800">500+</h4>
              <p className="text-xs font-bold text-muted-foreground uppercase tracking-widest mt-1">Departments</p>
            </div>
            <div className="text-center">
              <h4 className="font-black text-2xl text-gov-blue-800">100%</h4>
              <p className="text-xs font-bold text-muted-foreground uppercase tracking-widest mt-1">Verified Jobs</p>
            </div>
          </div>
        </div>
      </section>
    </div>
  );
}
