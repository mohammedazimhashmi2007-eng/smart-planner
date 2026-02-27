export function Footer() {
    return (
        <footer className="border-t bg-gov-blue-50">
            <div className="container mx-auto px-4 py-12 md:py-16">
                <div className="grid grid-cols-2 md:grid-cols-4 lg:grid-cols-5 gap-8">
                    <div className="col-span-2">
                        <div className="flex items-center space-x-2 mb-4">
                            <div className="h-6 w-6 bg-gov-blue-800 rounded-full flex items-center justify-center text-white font-bold text-[10px]">
                                GOI
                            </div>
                            <span className="font-bold text-gov-blue-800 uppercase tracking-wider">
                                Digital India
                            </span>
                        </div>
                        <p className="text-sm text-muted-foreground max-w-xs">
                            The National Job Portal is a centralized platform by the Government of India to connect job seekers with vacancies across various departments.
                        </p>
                    </div>
                    <div>
                        <h3 className="text-sm font-semibold mb-4 text-gov-blue-900">Job Seekers</h3>
                        <ul className="space-y-2 text-sm text-muted-foreground">
                            <li><a href="#" className="hover:underline">Search Jobs</a></li>
                            <li><a href="#" className="hover:underline">Career Advice</a></li>
                            <li><a href="#" className="hover:underline">Skill Development</a></li>
                        </ul>
                    </div>
                    <div>
                        <h3 className="text-sm font-semibold mb-4 text-gov-blue-900">Departments</h3>
                        <ul className="space-y-2 text-sm text-muted-foreground">
                            <li><a href="#" className="hover:underline">Post a Vacancy</a></li>
                            <li><a href="#" className="hover:underline">Guidelines</a></li>
                            <li><a href="#" className="hover:underline">Employer Login</a></li>
                        </ul>
                    </div>
                    <div>
                        <h3 className="text-sm font-semibold mb-4 text-gov-blue-900">Support</h3>
                        <ul className="space-y-2 text-sm text-muted-foreground">
                            <li><a href="#" className="hover:underline">Contact Us</a></li>
                            <li><a href="#" className="hover:underline">FAQs</a></li>
                            <li><a href="#" className="hover:underline">Grievance Redressal</a></li>
                        </ul>
                    </div>
                </div>
                <div className="mt-12 border-t pt-8 flex flex-col md:flex-row justify-between items-center gap-4">
                    <p className="text-xs text-muted-foreground">
                        © 2026 Government of India. All rights reserved. Managed by NIC.
                    </p>
                    <div className="flex gap-6 text-xs text-muted-foreground">
                        <a href="#" className="hover:underline">Privacy Policy</a>
                        <a href="#" className="hover:underline">Terms of Service</a>
                        <a href="#" className="hover:underline">Accessibility Statement</a>
                    </div>
                </div>
            </div>
        </footer>
    )
}
