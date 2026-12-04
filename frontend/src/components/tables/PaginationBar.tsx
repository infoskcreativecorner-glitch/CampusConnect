import { ChevronLeft, ChevronRight } from 'lucide-react';
import { Button } from '../common/Button';

interface PaginationBarProps {
  pageNumber: number;
  totalPages: number;
  totalCount: number;
  onPageChange: (page: number) => void;
}

export function PaginationBar({
  pageNumber,
  totalPages,
  totalCount,
  onPageChange,
}: PaginationBarProps) {
  if (totalCount === 0) return null;

  return (
    <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-slate-200 pt-4 text-sm text-slate-600">
      <p>
        Page <span className="font-semibold text-slate-900">{pageNumber}</span> of{' '}
        <span className="font-semibold text-slate-900">{Math.max(totalPages, 1)}</span> ({totalCount} total)
      </p>
      <div className="flex items-center gap-2">
        <Button
          variant="secondary"
          disabled={pageNumber <= 1}
          onClick={() => onPageChange(pageNumber - 1)}
        >
          <ChevronLeft className="h-4 w-4" />
          Previous
        </Button>
        <Button
          variant="secondary"
          disabled={pageNumber >= totalPages}
          onClick={() => onPageChange(pageNumber + 1)}
        >
          Next
          <ChevronRight className="h-4 w-4" />
        </Button>
      </div>
    </div>
  );
}
