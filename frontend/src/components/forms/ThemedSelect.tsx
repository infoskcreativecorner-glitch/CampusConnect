import {
  forwardRef,
  useCallback,
  useEffect,
  useImperativeHandle,
  useMemo,
  useRef,
  useState,
  type ChangeEventHandler,
  type FocusEventHandler,
} from 'react';
import { createPortal } from 'react-dom';
import { Check, ChevronDown } from 'lucide-react';
import { cn } from '../../utils/cn';

export interface SelectOption {
  value: string | number;
  label: string;
}

export interface ThemedSelectProps {
  id?: string;
  name?: string;
  label?: string;
  options: SelectOption[];
  value?: string | number;
  defaultValue?: string | number;
  placeholder?: string;
  includeEmptyOption?: boolean;
  compact?: boolean;
  disabled?: boolean;
  required?: boolean;
  error?: string;
  className?: string;
  onChange?: ChangeEventHandler<HTMLSelectElement>;
  onValueChange?: (value: string) => void;
  onBlur?: FocusEventHandler<HTMLSelectElement>;
}

interface MenuCoords {
  top?: number;
  bottom?: number;
  left: number;
  width: number;
  maxHeight: number;
}

/**
 * Custom CampusConnect Navy/Blue themed dropdown compatible with both
 * react-hook-form refs/reset() and controlled React state.
 */
export const ThemedSelect = forwardRef<HTMLSelectElement, ThemedSelectProps>(
  (
    {
      id,
      name,
      label,
      options,
      value,
      defaultValue,
      placeholder = 'Select an option',
      includeEmptyOption = true,
      compact = false,
      disabled = false,
      required,
      error,
      className,
      onChange,
      onValueChange,
      onBlur,
    },
    forwardedRef,
  ) => {
    const selectId = id ?? name;
    const nativeRef = useRef<HTMLSelectElement>(null);
    const triggerRef = useRef<HTMLButtonElement>(null);
    const menuRef = useRef<HTMLDivElement>(null);

    const [open, setOpen] = useState(false);
    const [activeIndex, setActiveIndex] = useState(-1);
    const [coords, setCoords] = useState<MenuCoords | null>(null);
    const [internalValue, setInternalValue] = useState<string>(() =>
      value !== undefined
        ? String(value)
        : defaultValue !== undefined
          ? String(defaultValue)
          : '',
    );

    useImperativeHandle(forwardedRef, () => nativeRef.current as HTMLSelectElement);

    // Sync controlled value prop
    useEffect(() => {
      if (value !== undefined) {
        setInternalValue(String(value));
      }
    }, [value]);

    // Keep internal display synced when react-hook-form reset()/setValue() mutates nativeRef.current.value
    useEffect(() => {
      const el = nativeRef.current;
      if (!el || value !== undefined) return;

      const descriptor = Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype, 'value');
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
    }, [value, options]);

    const currentValue = value !== undefined ? String(value) : internalValue;

    const menuItems = useMemo(() => {
      if (!includeEmptyOption) return options;
      return [{ value: '', label: placeholder }, ...options];
    }, [includeEmptyOption, options, placeholder]);

    const selectedOption = options.find((opt) => String(opt.value) === currentValue);
    const displayText = selectedOption?.label ?? placeholder;
    const hasSelection = Boolean(selectedOption);

    const updatePosition = useCallback(() => {
      const trigger = triggerRef.current;
      if (!trigger) return;

      const rect = trigger.getBoundingClientRect();
      const viewportHeight = window.innerHeight;
      const spaceBelow = viewportHeight - rect.bottom - 12;
      const spaceAbove = rect.top - 12;
      const openUpward = spaceBelow < 220 && spaceAbove > spaceBelow;
      const maxHeight = Math.min(264, Math.max(140, openUpward ? spaceAbove : spaceBelow));
      const minWidth = Math.max(rect.width, compact ? 76 : 190);
      const maxLeft = Math.max(8, window.innerWidth - minWidth - 8);

      setCoords({
        top: openUpward ? undefined : rect.bottom + 6,
        bottom: openUpward ? viewportHeight - rect.top + 6 : undefined,
        left: Math.min(rect.left, maxLeft),
        width: minWidth,
        maxHeight,
      });
    }, []);

    useEffect(() => {
      if (!open) return;
      updatePosition();

      const handleOutside = (e: MouseEvent) => {
        const target = e.target as Node;
        if (triggerRef.current?.contains(target) || menuRef.current?.contains(target)) {
          return;
        }
        setOpen(false);
      };

      const handleScrollOrResize = () => updatePosition();

      document.addEventListener('mousedown', handleOutside);
      window.addEventListener('scroll', handleScrollOrResize, true);
      window.addEventListener('resize', handleScrollOrResize);
      return () => {
        document.removeEventListener('mousedown', handleOutside);
        window.removeEventListener('scroll', handleScrollOrResize, true);
        window.removeEventListener('resize', handleScrollOrResize);
      };
    }, [open, updatePosition]);

    const commitValue = (nextVal: string) => {
      const el = nativeRef.current;
      if (el) {
        const descriptor = Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype, 'value');
        descriptor?.set?.call(el, nextVal);
        setInternalValue(nextVal);
        const syntheticEvent = new Event('change', { bubbles: true });
        el.dispatchEvent(syntheticEvent);
      } else {
        setInternalValue(nextVal);
      }
      onValueChange?.(nextVal);
      setOpen(false);
    };

    const handleTriggerKeyDown = (e: React.KeyboardEvent<HTMLButtonElement>) => {
      if (disabled) return;
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp' || e.key === 'Enter' || e.key === ' ') {
        e.preventDefault();
        if (!open) {
          const currentIdx = menuItems.findIndex((i) => String(i.value) === currentValue);
          setActiveIndex(currentIdx >= 0 ? currentIdx : 0);
          setOpen(true);
          return;
        }
      }
      if (!open) return;

      if (e.key === 'Escape') {
        e.preventDefault();
        setOpen(false);
      } else if (e.key === 'ArrowDown') {
        e.preventDefault();
        setActiveIndex((prev) => (prev + 1) % menuItems.length);
      } else if (e.key === 'ArrowUp') {
        e.preventDefault();
        setActiveIndex((prev) => (prev - 1 + menuItems.length) % menuItems.length);
      } else if (e.key === 'Enter' && activeIndex >= 0 && menuItems[activeIndex]) {
        e.preventDefault();
        commitValue(String(menuItems[activeIndex].value));
      }
    };

    return (
      <div className={cn(label ? 'space-y-1.5' : undefined, className)}>
        {label && (
          <label htmlFor={selectId} className="block text-sm font-semibold text-navy-950">
            {label}
          </label>
        )}

        {/* Hidden native select keeps react-hook-form & unit-test events 100% compatible */}
        <select
          id={selectId}
          name={name}
          ref={nativeRef}
          value={value}
          defaultValue={value === undefined ? defaultValue ?? '' : undefined}
          disabled={disabled}
          required={required}
          tabIndex={-1}
          aria-hidden="true"
          onChange={(e) => {
            setInternalValue(e.target.value);
            onChange?.(e);
            onValueChange?.(e.target.value);
          }}
          onBlur={onBlur}
          className="sr-only"
        >
          {includeEmptyOption && <option value="">{placeholder}</option>}
          {options.map((opt) => (
            <option key={opt.value} value={opt.value}>
              {opt.label}
            </option>
          ))}
        </select>

        <button
          ref={triggerRef}
          type="button"
          disabled={disabled}
          aria-haspopup="listbox"
          aria-expanded={open}
          aria-labelledby={selectId}
          onClick={() => {
            if (disabled) return;
            const currentIdx = menuItems.findIndex((i) => String(i.value) === currentValue);
            setActiveIndex(currentIdx >= 0 ? currentIdx : 0);
            setOpen((prev) => !prev);
          }}
          onKeyDown={handleTriggerKeyDown}
          onBlur={() => {
            if (!open && nativeRef.current && onBlur) {
              onBlur({
                target: nativeRef.current,
                currentTarget: nativeRef.current,
              } as React.FocusEvent<HTMLSelectElement>);
            }
          }}
          className={cn(
            'flex w-full items-center justify-between gap-2 border border-slate-200 bg-slate-50/75 text-left transition-all duration-150 hover:border-brand-300 hover:bg-white focus:border-brand-500 focus:bg-white focus:outline-none focus:ring-2 focus:ring-brand-500/20 disabled:cursor-not-allowed disabled:bg-slate-100 disabled:text-slate-400',
            compact
              ? 'h-8 rounded-lg px-2.5 text-xs font-semibold'
              : 'h-10 rounded-xl px-3.5 text-sm sm:h-11',
            open && 'border-brand-500 bg-white ring-2 ring-brand-500/20 shadow-xs',
            error && 'border-rose-400 focus:border-rose-500 focus:ring-rose-500/20',
          )}
        >
          <span className={cn('truncate', hasSelection ? 'font-medium text-slate-900' : 'text-slate-500')}>
            {displayText}
          </span>
          <ChevronDown
            className={cn(
              'h-4 w-4 shrink-0 text-brand-600 transition-transform duration-200',
              open && 'rotate-180',
            )}
          />
        </button>

        {error && <p className="text-xs font-medium text-rose-600">{error}</p>}

        {open &&
          coords &&
          createPortal(
            <div
              ref={menuRef}
              role="listbox"
              style={{
                position: 'fixed',
                top: coords.top,
                bottom: coords.bottom,
                left: coords.left,
                minWidth: coords.width,
                maxHeight: coords.maxHeight,
              }}
              className="animate-scale-in z-[90] overflow-y-auto rounded-2xl border border-blue-100 bg-white/95 p-1.5 shadow-xl shadow-blue-950/15 backdrop-blur-md"
            >
              {menuItems.map((opt, idx) => {
                const strVal = String(opt.value);
                const isSelected = currentValue === strVal;
                const isHighlighted = idx === activeIndex;
                return (
                  <button
                    key={`${strVal}-${idx}`}
                    type="button"
                    role="option"
                    aria-selected={isSelected}
                    onMouseEnter={() => setActiveIndex(idx)}
                    onClick={() => commitValue(strVal)}
                    className={cn(
                      'flex w-full items-center justify-between gap-2 rounded-xl px-3 py-2 text-left text-sm transition-colors duration-100',
                      isSelected
                        ? 'bg-gradient-to-r from-[#0F294A] to-[#1D4ED8] font-semibold text-white shadow-sm'
                        : isHighlighted
                          ? 'bg-[#EFF6FF] font-medium text-[#1D4ED8]'
                          : 'text-slate-700 hover:bg-[#EFF6FF] hover:text-[#1D4ED8]',
                    )}
                  >
                    <span className="truncate">{opt.label}</span>
                    {isSelected && <Check className="h-4 w-4 shrink-0 text-white" />}
                  </button>
                );
              })}
            </div>,
            document.body,
          )}
      </div>
    );
  },
);

ThemedSelect.displayName = 'ThemedSelect';
