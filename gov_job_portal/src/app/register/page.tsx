"use client";

import { useState } from "react";
import { Button } from "@/components/ui/Button";
import { Input } from "@/components/ui/Input";
import { generateCredentials } from "@/lib/auth-utils";
import { ShieldCheck, Mail, Phone, ArrowRight, CheckCircle2, Copy, Eye, EyeOff } from "lucide-react";
import Link from "next/link";

export default function RegisterPage() {
    const [step, setStep] = useState(1);
    const [email, setEmail] = useState("");
    const [phone, setPhone] = useState("");
    const [credentials, setCredentials] = useState<{ userId?: string; password?: string }>({});
    const [isPasswordVisible, setIsPasswordVisible] = useState(false);
    const [copied, setCopied] = useState(false);

    const handleRegister = (e: React.FormEvent) => {
        e.preventDefault();
        // Simulate API call
        const creds = generateCredentials();
        setCredentials(creds);
        setStep(2);
    };

    const copyToClipboard = (text: string) => {
        navigator.clipboard.writeText(text);
        setCopied(true);
        setTimeout(() => setCopied(false), 2000);
    };

    return (
        <div className="min-h-[calc(100vh-4rem)] bg-gov-blue-50/30 flex items-center justify-center p-4">
            <div className="max-w-md w-full">
                {step === 1 ? (
                    <div className="bg-white rounded-3xl shadow-2xl border border-gov-blue-100 p-8 lg:p-10">
                        <div className="flex justify-center mb-6">
                            <div className="h-16 w-16 bg-gov-blue-50 text-gov-blue-600 rounded-2xl flex items-center justify-center shadow-inner">
                                <ShieldCheck className="h-8 w-8" />
                            </div>
                        </div>

                        <h2 className="text-2xl font-bold text-center text-gov-blue-800 mb-2">Create Portal Account</h2>
                        <p className="text-sm text-center text-muted-foreground mb-8">
                            Register to access job applications and track status.
                        </p>

                        <form onSubmit={handleRegister} className="space-y-6">
                            <div className="space-y-2">
                                <label className="text-sm font-bold text-gov-blue-700 ml-1">Email Address</label>
                                <div className="relative">
                                    <Mail className="absolute left-3 top-3 h-4 w-4 text-gov-blue-200" />
                                    <Input
                                        required
                                        type="email"
                                        placeholder="name@example.com"
                                        className="pl-10 h-11 border-gov-blue-100 focus:ring-gov-accent-blue"
                                        value={email}
                                        onChange={(e) => setEmail(e.target.value)}
                                    />
                                </div>
                            </div>

                            <div className="space-y-2">
                                <label className="text-sm font-bold text-gov-blue-700 ml-1">Phone Number</label>
                                <div className="relative">
                                    <Phone className="absolute left-3 top-3 h-4 w-4 text-gov-blue-200" />
                                    <Input
                                        required
                                        type="tel"
                                        placeholder="+91 98765 43210"
                                        className="pl-10 h-11 border-gov-blue-100 focus:ring-gov-accent-blue"
                                        value={phone}
                                        onChange={(e) => setPhone(e.target.value)}
                                    />
                                </div>
                            </div>

                            <Button type="submit" className="w-full h-12 font-bold uppercase tracking-widest bg-gov-accent-blue hover:bg-gov-blue-900 shadow-lg shadow-gov-blue-900/20">
                                Register & Generate ID
                                <ArrowRight className="ml-2 h-4 w-4" />
                            </Button>
                        </form>

                        <p className="mt-8 text-center text-xs text-muted-foreground">
                            By registering, you agree to our <a href="#" className="text-gov-accent-blue font-bold hover:underline">Terms of Service</a> and <a href="#" className="text-gov-accent-blue font-bold hover:underline">Privacy Policy</a>.
                        </p>
                    </div>
                ) : (
                    <div className="bg-white rounded-3xl shadow-2xl border border-gov-accent-green/20 p-8 lg:p-10 text-center animate-in fade-in zoom-in duration-500">
                        <div className="flex justify-center mb-6">
                            <div className="h-20 w-20 bg-gov-accent-green/10 text-gov-accent-green rounded-full flex items-center justify-center">
                                <CheckCircle2 className="h-10 w-10" />
                            </div>
                        </div>

                        <h2 className="text-2xl font-bold text-gov-blue-800 mb-2">Registration Successful!</h2>
                        <p className="text-sm text-muted-foreground mb-8">
                            Your unique credentials have been generated. Please save them securely.
                        </p>

                        <div className="space-y-4 text-left mb-8">
                            <div className="p-4 bg-gov-blue-50 rounded-xl border border-gov-blue-100">
                                <div className="flex justify-between items-center mb-1">
                                    <span className="text-[10px] font-bold text-gov-blue-600 uppercase tracking-widest">User ID</span>
                                    <button onClick={() => copyToClipboard(credentials.userId!)} className="text-gov-blue-400 hover:text-gov-blue-600 transition-colors">
                                        <Copy className="h-3 w-3" />
                                    </button>
                                </div>
                                <div className="text-lg font-mono font-bold text-gov-blue-900">{credentials.userId}</div>
                            </div>

                            <div className="p-4 bg-gov-blue-50 rounded-xl border border-gov-blue-100">
                                <div className="flex justify-between items-center mb-1">
                                    <span className="text-[10px] font-bold text-gov-blue-600 uppercase tracking-widest">Password</span>
                                    <div className="flex gap-2">
                                        <button onClick={() => setIsPasswordVisible(!isPasswordVisible)} className="text-gov-blue-400 hover:text-gov-blue-600 transition-colors">
                                            {isPasswordVisible ? <EyeOff className="h-3 w-3" /> : <Eye className="h-3 w-3" />}
                                        </button>
                                        <button onClick={() => copyToClipboard(credentials.password!)} className="text-gov-blue-400 hover:text-gov-blue-600 transition-colors">
                                            <Copy className="h-3 w-3" />
                                        </button>
                                    </div>
                                </div>
                                <div className="text-lg font-mono font-bold text-gov-blue-900 tracking-wider">
                                    {isPasswordVisible ? credentials.password : "••••••••••••"}
                                </div>
                            </div>
                        </div>

                        {copied && (
                            <div className="mb-4 text-xs font-bold text-gov-accent-green bg-gov-accent-green/10 py-1 px-3 rounded-full inline-block animate-bounce">
                                Copied to clipboard!
                            </div>
                        )}

                        <Link href="/login" className="block">
                            <Button variant="primary" className="w-full h-12 font-bold uppercase tracking-widest bg-gov-blue-800 hover:bg-gov-blue-900">
                                Go to Sign In
                            </Button>
                        </Link>

                        <p className="mt-6 text-[10px] text-muted-foreground italic">
                            * Note: For security, this password will not be shown again. Please write it down.
                        </p>
                    </div>
                )}
            </div>
        </div>
    );
}
