import { ShieldAlert } from 'lucide-react';
import { Link } from 'react-router-dom';

export function UnauthorizedPage() {
  return (
    <div className="flex min-h-screen flex-col items-center justify-center bg-slate-50 px-4 text-center">
      <div className="rounded-2xl border border-slate-200 bg-white p-8 shadow-sm">
        <ShieldAlert className="mx-auto h-10 w-10 text-rose-600" />
        <h1 className="mt-4 text-xl font-bold text-slate-900">Access Denied</h1>
        <p className="mt-2 max-w-sm text-sm text-slate-500">
          Your account role does not have permission to view this page.
        </p>
        <Link
          to="/login"
          className="mt-5 inline-flex rounded-lg bg-navy-900 px-4 py-2 text-sm font-semibold text-white hover:bg-navy-800"
        >
          Return to Login
        </Link>
      </div>
    </div>
  );
}
