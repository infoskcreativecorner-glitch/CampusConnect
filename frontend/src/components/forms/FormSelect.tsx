import { forwardRef, type SelectHTMLAttributes } from 'react';
import { ThemedSelect, type SelectOption } from './ThemedSelect';

interface FormSelectProps extends SelectHTMLAttributes<HTMLSelectElement> {
  label: string;
  options: SelectOption[];
  placeholder?: string;
  error?: string;
}

export const FormSelect = forwardRef<HTMLSelectElement, FormSelectProps>(
  (
    { label, options, placeholder = 'Select an option', error, className, value, defaultValue, ...props },
    ref,
  ) => {
    const normalizedValue = Array.isArray(value) ? value[0] : (value as string | number | undefined);
    const normalizedDefault = Array.isArray(defaultValue)
      ? defaultValue[0]
      : (defaultValue as string | number | undefined);

    return (
      <ThemedSelect
        ref={ref}
        label={label}
        options={options}
        placeholder={placeholder}
        error={error}
        className={className}
        value={normalizedValue}
        defaultValue={normalizedDefault}
        {...props}
      />
    );
  },
);

FormSelect.displayName = 'FormSelect';
