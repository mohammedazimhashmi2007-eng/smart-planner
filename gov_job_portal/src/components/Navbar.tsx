import Link from 'next/link'
import { Button } from './ui/Button'
import { Search, User, Bell } from 'lucide-react'

export function Navbar() {
    return (
        <nav className="sticky top-0 z-50 w-full border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
            <div className="container mx-auto flex h-16 items-center justify-between px-4">
                <div className="flex items-center gap-6 md:gap-10">
                    <Link href="/" className="flex items-center space-x-2">
                        <div className="h-8 w-8 bg-gov-blue-800 rounded-full flex items-center justify-center text-white font-bold text-xs">
                            GOI
                        </div>
                        <span className="hidden font-bold sm:inline-block text-gov-blue-800">
                            National Job Portal
                        </span>
                    </Link>
                    <nav className="hidden md:flex gap-6 text-sm font-medium text-muted-foreground">
                        <Link href="/jobs" className="transition-colors hover:text-foreground">Jobs</Link>
                        <Link href="/notifications" className="transition-colors hover:text-foreground">Notifications</Link>
                        <Link href="/about" className="transition-colors hover:text-foreground">About</Link>
                        <Link href="/help" className="transition-colors hover:text-foreground">Help</Link>
                    </nav>
                </div>
                <div className="flex items-center gap-4">
                    <div className="hidden lg:flex relative">
                        <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
                        <input
                            type="search"
                            placeholder="Search jobs..."
                            className="pl-8 h-9 w-64 rounded-md border border-input bg-background px-3 py-1 text-sm shadow-sm transition-colors file:border-0 file:bg-transparent file:text-sm file:font-medium placeholder:text-muted-foreground focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-ring"
                        />
                    </div>
                    <Link href="/register">
                        <Button variant="outline" size="sm">Register</Button>
                    </Link>
                    <Link href="/login">
                        <Button size="sm">Sign In</Button>
                    </Link>
                </div>
            </div>
        </nav>
    )
}
