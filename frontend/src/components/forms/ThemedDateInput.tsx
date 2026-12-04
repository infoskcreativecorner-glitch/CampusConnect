import {
  forwardRef,
  useCallback,
  useEffect,
  useImperativeHandle,
  useMemo,
  useRef,
  useState,
  type InputHTMLAttributes,
} from 'react';
import { createPortal } from 'react-dom';
import {
  Calendar,
  CalendarClock,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Clock,
  X,
} from 'lucide-react';
import { cn } from '../../utils/cn';
import { ThemedSelect } from './ThemedSelect';

const MONTHS = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const SHORT_MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const WEEKDAYS = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

interface ThemedDateInputProps extends Omit<InputHTMLAttributes<HTMLInputElement>, 'type'> {
  label: string;
  type: 'date' | 'datetime-local';
  error?: string;
}

interface PopoverCoords {
  top?: number;
  bottom?: number;
  left: number;
}

function pad2(n: number): string {
  return String(n).padStart(2, '0');
}

function parseDateValue(raw: string): { year: number; month: number; day: number; hour: number; minute: number } | null {
  if (!raw) return null;
  const match = raw.match(/^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?/);
  if (!match) return null;
  const year = Number(match[1]);
  const month = Number(match[2]) - 1;
  const day = Number(match[3]);
  const hour = match[4] !== undefined ? Number(match[4]) : 9;
  const minute = match[5] !== undefined ? Number(match[5]) : 0;
  if (Number.isNaN(year) || Number.isNaN(month) || Number.isNaN(day)) return null;
  return { year, month, day, hour, minute };
}

function formatDisplayValue(raw: string, isDateTime: boolean): string {
  const parsed = parseDateValue(raw);
  if (!parsed) return '';
  const datePart = `${pad2(parsed.day)} ${SHORT_MONTHS[parsed.month]} ${parsed.year}`;
  if (!isDateTime) return datePart;
  const hour12 = parsed.hour % 12 || 12;
  const ampm = parsed.hour >= 12 ? 'PM' : 'AM';
  return `${datePart} · ${pad2(hour12)}:${pad2(parsed.minute)} ${ampm}`;
}

/**
 * Custom CampusConnect Navy/Blue calendar & time picker replacing native browser date popups.
 * Preserves full compatibility with react-hook-form refs/reset() and controlled React values.
 */
export const ThemedDateInput = forwardRef<HTMLInputElement, ThemedDateInputProps>(
  ({ label, type, error, className, id, name, value, defaultValue, disabled, onChange, onBlur, required, ...rest }, forwardedRef) => {
    const inputId = id ?? name;
    const isDateTime = type === 'datetime-local';
    const nativeRef = useRef<HTMLInputElement>(null);
    const triggerRef = useRef<HTMLButtonElement>(null);
    const popoverRef = useRef<HTMLDivElement>(null);

    const [open, setOpen] = useState(false);
    const [pickerMode, setPickerMode] = useState<'days' | 'months' | 'years'>('days');
    const [coords, setCoords] = useState<PopoverCoords | null>(null);
    const [internalValue, setInternalValue] = useState<string>(() =>
      value !== undefined ? String(value) : defaultValue !== undefined ? String(defaultValue) : '',
    );

    const today = useMemo(() => new Date(), []);
    const initialParsed = parseDateValue(value !== undefined ? String(value) : internalValue);
    const [viewYear, setViewYear] = useState<number>(initialParsed?.year ?? today.getFullYear());
    const [viewMonth, setViewMonth] = useState<number>(initialParsed?.month ?? today.getMonth());
    const [selectedHour, setSelectedHour] = useState<number>(initialParsed?.hour ?? 10);
    const [selectedMinute, setSelectedMinute] = useState<number>(initialParsed?.minute ?? 0);

    useImperativeHandle(forwardedRef, () => nativeRef.current as HTMLInputElement);

    useEffect(() => {
      if (value !== undefined) {
        setInternalValue(String(value));
      }
    }, [value]);

    // Sync with react-hook-form reset()/setValue()
    useEffect(() => {
      const el = nativeRef.current;
      if (!el || value !== undefined) return;

      const descriptor = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value');
      if (!descriptor?.get || !descriptor?.set) return;

      Object.defineProperty(el, 'value', {
        configurable: true,
        get() {
          return descriptor.get!.call(el);
        },
        set(nextVal: string) {
          descriptor.set!.call(el, nextVal);
          setInternalValue(nextVal ?? '');
        },
      });

      setInternalValue(el.value ?? '');

      return () => {
        delete (el as unknown as { value?: string }).value;
      };
    }, [value]);

    const currentValue = value !== undefined ? String(value) : internalValue;
    const parsedSelected = useMemo(() => parseDateValue(currentValue), [currentValue]);

    useEffect(() => {
      if (open && parsedSelected) {
        setViewYear(parsedSelected.year);
        setViewMonth(parsedSelected.month);
        setSelectedHour(parsedSelected.hour);
        setSelectedMinute(parsedSelected.minute);
      }
    }, [open, parsedSelected]);

    const updatePosition = useCallback(() => {
      const trigger = triggerRef.current;
      if (!trigger) return;
      const rect = trigger.getBoundingClientRect();
      const viewportHeight = window.innerHeight;
      const popoverHeight = isDateTime ? 410 : 350;
      const spaceBelow = viewportHeight - rect.bottom - 12;
      const spaceAbove = rect.top - 12;
      const openUpward = spaceBelow < popoverHeight && spaceAbove > spaceBelow;
      const popoverWidth = Math.min(320, window.innerWidth - 16);
      const maxLeft = Math.max(8, window.innerWidth - popoverWidth - 8);

      setCoords({
        top: openUpward ? undefined : rect.bottom + 6,
        bottom: openUpward ? viewportHeight - rect.top + 6 : undefined,
        left: Math.min(rect.left, maxLeft),
      });
    }, [isDateTime]);

    useEffect(() => {
      if (!open) return;
      updatePosition();

      const handleOutside = (e: MouseEvent) => {
        const target = e.target as Node;
        if (triggerRef.current?.contains(target) || popoverRef.current?.contains(target)) {
          return;
        }
        setOpen(false);
      };
      const handleEscape = (e: KeyboardEvent) => {
        if (e.key === 'Escape') setOpen(false);
      };
      const handleReposition = () => updatePosition();

      document.addEventListener('mousedown', handleOutside);
      document.addEventListener('keydown', handleEscape);
      window.addEventListener('scroll', handleReposition, true);
      window.addEventListener('resize', handleReposition);
      return () => {
        document.removeEventListener('mousedown', handleOutside);
        document.removeEventListener('keydown', handleEscape);
        window.removeEventListener('scroll', handleReposition, true);
        window.removeEventListener('resize', handleReposition);
      };
    }, [open, updatePosition]);

    const commitValue = (nextVal: string, closeAfter = false) => {
      const el = nativeRef.current;
      if (el) {
        const descriptor = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value');
        descriptor?.set?.call(el, nextVal);
        setInternalValue(nextVal);
        el.dispatchEvent(new Event('change', { bubbles: true }));
      } else {
        setInternalValue(nextVal);
      }
      if (closeAfter) setOpen(false);
    };

    const handleDaySelect = (year: number, month: number, day: number) => {
      const dateStr = `${year}-${pad2(month + 1)}-${pad2(day)}`;
      const nextVal = isDateTime ? `${dateStr}T${pad2(selectedHour)}:${pad2(selectedMinute)}` : dateStr;
      commitValue(nextVal, !isDateTime);
    };

    const handleTimeChange = (hour: number, minute: number) => {
      setSelectedHour(hour);
      setSelectedMinute(minute);
      const base = parsedSelected ?? {
        year: viewYear,
        month: viewMonth,
        day: today.getDate(),
      };
      commitValue(`${base.year}-${pad2(base.month + 1)}-${pad2(base.day)}T${pad2(hour)}:${pad2(minute)}`, false);
    };

    const calendarDays = useMemo(() => {
      const firstDayOfMonth = new Date(viewYear, viewMonth, 1).getDay();
      const daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate();
      const daysInPrevMonth = new Date(viewYear, viewMonth, 0).getDate();

      const cells: Array<{ year: number; month: number; day: number; inCurrentMonth: boolean }> = [];

      for (let i = firstDayOfMonth - 1; i >= 0; i--) {
        const prevMonth = viewMonth === 0 ? 11 : viewMonth - 1;
        const prevYear = viewMonth === 0 ? viewYear - 1 : viewYear;
        cells.push({ year: prevYear, month: prevMonth, day: daysInPrevMonth - i, inCurrentMonth: false });
      }

      for (let d = 1; d <= daysInMonth; d++) {
        cells.push({ year: viewYear, month: viewMonth, day: d, inCurrentMonth: true });
      }

      while (cells.length < 42) {
        const offset = cells.length - (firstDayOfMonth + daysInMonth) + 1;
        const nextMonth = viewMonth === 11 ? 0 : viewMonth + 1;
        const nextYear = viewMonth === 11 ? viewYear + 1 : viewYear;
        cells.push({ year: nextYear, month: nextMonth, day: offset, inCurrentMonth: false });
      }

      return cells;
    }, [viewYear, viewMonth]);

    const yearsRange = useMemo(() => {
      const current = today.getFullYear();
      const list: number[] = [];
      for (let y = current + 6; y >= 1975; y--) list.push(y);
      return list;
    }, [today]);

    const displayLabel = formatDisplayValue(currentValue, isDateTime);

    return (
      <div className="space-y-1.5">
        <label htmlFor={inputId} className="block text-sm font-semibold text-navy-950">
          {label}
        </label>

        {/* Hidden native input for react-hook-form refs, reset(), and form submission */}
        <input
          id={inputId}
          name={name}
          ref={nativeRef}
          type={type}
          value={value}
          defaultValue={value === undefined ? defaultValue : undefined}
          disabled={disabled}
          required={required}
          tabIndex={-1}
          aria-hidden="true"
          onChange={(e) => {
            setInternalValue(e.target.value);
            onChange?.(e);
          }}
          onBlur={onBlur}
          className="sr-only"
          {...rest}
        />

        <div
          className={cn(
            'flex h-10 w-full items-center justify-between gap-2 rounded-xl border border-slate-200 bg-slate-50/75 px-3 text-sm transition-all duration-150 hover:border-brand-300 hover:bg-white sm:h-11',
            open && 'border-brand-500 bg-white ring-2 ring-brand-500/20 shadow-xs',
            error && 'border-rose-400',
            disabled && 'cursor-not-allowed bg-slate-100 opacity-70',
            className,
          )}
        >
          <button
            ref={triggerRef}
            type="button"
            disabled={disabled}
            onClick={() => {
              if (disabled) return;
              setPickerMode('days');
              setOpen((prev) => !prev);
            }}
            className="flex min-w-0 flex-1 items-center gap-2.5 text-left focus:outline-none"
          >
            <span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-blue-100/80 text-brand-600">
              {isDateTime ? <CalendarClock className="h-4 w-4" /> : <Calendar className="h-4 w-4" />}
            </span>
            <span className={cn('truncate', displayLabel ? 'font-medium text-slate-900' : 'text-slate-400')}>
              {displayLabel || (isDateTime ? 'Select date & time' : 'Select date')}
            </span>
          </button>

          <div className="flex shrink-0 items-center gap-1">
            {currentValue && !disabled && (
              <button
                type="button"
                aria-label="Clear date"
                onClick={() => commitValue('', false)}
                className="rounded-md p-1 text-slate-400 transition-colors hover:bg-rose-50 hover:text-rose-600"
              >
                <X className="h-3.5 w-3.5" />
              </button>
            )}
            <ChevronDown
              className={cn(
                'h-4 w-4 text-brand-600 transition-transform duration-200',
                open && 'rotate-180',
              )}
            />
          </div>
        </div>

        {error && <p className="text-xs font-medium text-rose-600">{error}</p>}

        {open &&
          coords &&
          createPortal(
            <div
              ref={popoverRef}
              style={{
                position: 'fixed',
                top: coords.top,
                bottom: coords.bottom,
                left: coords.left,
              }}
              className="animate-scale-in z-[90] w-[304px] rounded-2xl border border-blue-100 bg-white p-3.5 shadow-2xl shadow-blue-950/15 sm:w-[320px]"
            >
              {/* Navy-Blue Template Header */}
              <div className="mb-3 flex items-center justify-between rounded-xl bg-gradient-to-r from-[#0F294A] to-[#1D4ED8] px-2.5 py-2 text-white shadow-sm">
                <button
                  type="button"
                  aria-label="Previous month"
                  onClick={() => {
                    if (viewMonth === 0) {
                      setViewMonth(11);
                      setViewYear((y) => y - 1);
                    } else {
                      setViewMonth((m) => m - 1);
                    }
                  }}
                  className="rounded-lg p-1 text-white/90 transition hover:bg-white/15"
                >
                  <ChevronLeft className="h-4 w-4" />
                </button>

                <div className="flex items-center gap-1.5 text-sm font-bold">
                  <button
                    type="button"
                    onClick={() => setPickerMode((m) => (m === 'months' ? 'days' : 'months'))}
                    className="rounded-lg px-2 py-0.5 transition hover:bg-white/15"
                  >
                    {MONTHS[viewMonth]}
                  </button>
                  <button
                    type="button"
                    onClick={() => setPickerMode((m) => (m === 'years' ? 'days' : 'years'))}
                    className="rounded-lg px-2 py-0.5 transition hover:bg-white/15"
                  >
                    {viewYear}
                  </button>
                </div>

                <button
                  type="button"
                  aria-label="Next month"
                  onClick={() => {
                    if (viewMonth === 11) {
                      setViewMonth(0);
                      setViewYear((y) => y + 1);
                    } else {
                      setViewMonth((m) => m + 1);
                    }
                  }}
                  className="rounded-lg p-1 text-white/90 transition hover:bg-white/15"
                >
                  <ChevronRight className="h-4 w-4" />
                </button>
              </div>

              {pickerMode === 'years' ? (
                <div className="grid max-h-56 grid-cols-4 gap-1.5 overflow-y-auto p-1">
                  {yearsRange.map((yr) => (
                    <button
                      key={yr}
                      type="button"
                      onClick={() => {
                        setViewYear(yr);
                        setPickerMode('days');
                      }}
                      className={cn(
                        'rounded-xl py-2 text-xs font-semibold transition',
                        yr === viewYear
                          ? 'bg-gradient-to-r from-[#0F294A] to-[#1D4ED8] text-white shadow-sm'
                          : 'text-slate-700 hover:bg-[#EFF6FF] hover:text-brand-700',
                      )}
                    >
                      {yr}
                    </button>
                  ))}
                </div>
              ) : pickerMode === 'months' ? (
                <div className="grid grid-cols-3 gap-1.5 p-1">
                  {SHORT_MONTHS.map((mName, mIdx) => (
                    <button
                      key={mName}
                      type="button"
                      onClick={() => {
                        setViewMonth(mIdx);
                        setPickerMode('days');
                      }}
                      className={cn(
                        'rounded-xl py-2.5 text-xs font-semibold transition',
                        mIdx === viewMonth
                          ? 'bg-gradient-to-r from-[#0F294A] to-[#1D4ED8] text-white shadow-sm'
                          : 'text-slate-700 hover:bg-[#EFF6FF] hover:text-brand-700',
                      )}
                    >
                      {mName}
                    </button>
                  ))}
                </div>
              ) : (
                <>
                  <div className="mb-1.5 grid grid-cols-7 text-center">
                    {WEEKDAYS.map((wd) => (
                      <span
                        key={wd}
                        className="py-1 text-[11px] font-bold uppercase tracking-wider text-brand-700/75"
                      >
                        {wd}
                      </span>
                    ))}
                  </div>

                  <div className="grid grid-cols-7 gap-1">
                    {calendarDays.map((cell, idx) => {
                      const isToday =
                        cell.year === today.getFullYear() &&
                        cell.month === today.getMonth() &&
                        cell.day === today.getDate();
                      const isSelected =
                        parsedSelected !== null &&
                        cell.year === parsedSelected.year &&
                        cell.month === parsedSelected.month &&
                        cell.day === parsedSelected.day;

                      return (
                        <button
                          key={`${cell.year}-${cell.month}-${cell.day}-${idx}`}
                          type="button"
                          onClick={() => handleDaySelect(cell.year, cell.month, cell.day)}
                          className={cn(
                            'flex h-8 w-full items-center justify-center rounded-xl text-xs transition-all duration-100',
                            !cell.inCurrentMonth && 'text-slate-300',
                            cell.inCurrentMonth && !isSelected && 'font-medium text-slate-700',
                            !isSelected && 'hover:bg-[#EFF6FF] hover:text-brand-700',
                            isToday &&
                              !isSelected &&
                              'bg-blue-50 font-bold text-brand-700 ring-1 ring-brand-300',
                            isSelected &&
                              'bg-gradient-to-br from-[#0F294A] to-[#2563EB] font-bold text-white shadow-sm shadow-blue-900/25',
                          )}
                        >
                          {cell.day}
                        </button>
                      );
                    })}
                  </div>
                </>
              )}

              {isDateTime && (
                <div className="mt-3 flex items-center justify-between gap-2 rounded-xl border border-blue-100 bg-[#EFF6FF]/70 px-3 py-2">
                  <span className="flex items-center gap-1.5 text-xs font-semibold text-navy-900">
                    <Clock className="h-3.5 w-3.5 text-brand-600" />
                    Time
                  </span>
                  <div className="flex items-center gap-1.5">
                    <ThemedSelect
                      compact
                      includeEmptyOption={false}
                      value={selectedHour}
                      onValueChange={(val) => handleTimeChange(Number(val), selectedMinute)}
                      options={Array.from({ length: 24 }, (_, h) => ({
                        value: h,
                        label: pad2(h),
                      }))}
                      className="w-[68px]"
                    />
                    <span className="text-xs font-bold text-navy-900">:</span>
                    <ThemedSelect
                      compact
                      includeEmptyOption={false}
                      value={selectedMinute}
                      onValueChange={(val) => handleTimeChange(selectedHour, Number(val))}
                      options={Array.from({ length: 12 }, (_, idx) => ({
                        value: idx * 5,
                        label: pad2(idx * 5),
                      }))}
                      className="w-[68px]"
                    />
                  </div>
                </div>
              )}

              <div className="mt-3 flex items-center justify-between border-t border-slate-100 pt-2.5">
                <button
                  type="button"
                  onClick={() => {
                    const y = today.getFullYear();
                    const m = today.getMonth();
                    const d = today.getDate();
                    setViewYear(y);
                    setViewMonth(m);
                    handleDaySelect(y, m, d);
                  }}
                  className="rounded-lg px-2.5 py-1 text-xs font-semibold text-brand-600 transition hover:bg-blue-50"
                >
                  Today
                </button>
                <div className="flex items-center gap-1.5">
                  <button
                    type="button"
                    onClick={() => commitValue('', true)}
                    className="rounded-lg px-2.5 py-1 text-xs font-medium text-slate-500 transition hover:bg-slate-100 hover:text-slate-700"
                  >
                    Clear
                  </button>
                  <button
                    type="button"
                    onClick={() => setOpen(false)}
                    className="rounded-lg bg-gradient-to-r from-[#0F294A] to-[#1D4ED8] px-3 py-1 text-xs font-semibold text-white shadow-xs transition hover:opacity-95"
                  >
                    Done
                  </button>
                </div>
              </div>
            </div>,
            document.body,
          )}
      </div>
    );
  },
);

ThemedDateInput.displayName = 'ThemedDateInput';
