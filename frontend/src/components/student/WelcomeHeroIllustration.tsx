export function WelcomeHeroIllustration() {
  return (
    <svg
      viewBox="0 0 260 190"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className="animate-float-slow h-36 w-48 shrink-0 select-none sm:h-44 sm:w-56 xl:h-48 xl:w-64"
      aria-hidden="true"
    >
      {/* Soft clouds and sky circles */}
      <ellipse cx="145" cy="166" rx="95" ry="12" fill="#BFDBFE" fillOpacity="0.65" />
      <circle cx="62" cy="54" r="18" fill="#FFFFFF" fillOpacity="0.55" />
      <circle cx="212" cy="48" r="24" fill="#FFFFFF" fillOpacity="0.45" />

      {/* Paper airplane */}
      <path d="M56 36L88 46L66 56L56 36Z" fill="#60A5FA" />
      <path d="M56 36L66 56L72 50L56 36Z" fill="#2563EB" />
      <path
        d="M28 70C42 66 52 60 58 52"
        stroke="#60A5FA"
        strokeWidth="2"
        strokeDasharray="4 4"
        strokeLinecap="round"
      />

      {/* Potted plant on right */}
      <path d="M214 142H234L230 166H218L214 142Z" fill="#64748B" />
      <ellipse cx="224" cy="142" rx="11" ry="3" fill="#475569" />
      <path d="M224 142C224 130 214 120 208 118C214 126 218 134 222 142Z" fill="#10B981" />
      <path d="M224 142C226 126 236 116 242 116C236 124 230 132 226 142Z" fill="#34D399" />
      <path d="M224 142C224 124 224 112 224 106C228 118 228 130 225 142Z" fill="#059669" />

      {/* Backpack behind student */}
      <rect x="106" y="76" width="52" height="58" rx="14" fill="#1E40AF" />
      <rect x="114" y="84" width="36" height="44" rx="10" fill="#2563EB" />

      {/* Legs cross-legged */}
      <path d="M98 144C108 134 128 138 140 148L108 158C96 156 92 150 98 144Z" fill="#0F172A" />
      <path d="M168 144C158 134 138 138 126 148L158 158C170 156 174 150 168 144Z" fill="#1E293B" />

      {/* Hoodie torso */}
      <path d="M108 88C108 78 120 72 133 72C146 72 158 78 158 88L162 136H104L108 88Z" fill="#2563EB" />
      <path d="M122 74L133 94L144 74" fill="#1D4ED8" />

      {/* Left arm waving / fist pump */}
      <path d="M156 92L178 72L186 78L162 108Z" fill="#3B82F6" />
      <circle cx="184" cy="68" r="7" fill="#FDBA74" />

      {/* Right arm holding laptop */}
      <path d="M108 92L94 122L106 128L116 106Z" fill="#3B82F6" />

      {/* Head & Hair */}
      <circle cx="133" cy="54" r="16" fill="#FED7AA" />
      <path
        d="M117 52C117 41 124 34 135 34C144 34 150 40 150 49C145 45 138 44 132 45C126 46 121 48 117 52Z"
        fill="#0F172A"
      />
      <circle cx="127" cy="54" r="1.8" fill="#0F172A" />
      <circle cx="139" cy="54" r="1.8" fill="#0F172A" />
      <path d="M128 61C131 64 136 64 139 61" stroke="#9A3412" strokeWidth="2" strokeLinecap="round" />

      {/* Laptop */}
      <rect x="108" y="114" width="52" height="34" rx="4" fill="#E2E8F0" stroke="#94A3B8" strokeWidth="1.5" />
      <circle cx="134" cy="131" r="3" fill="#94A3B8" />
      <rect x="102" y="146" width="64" height="5" rx="2.5" fill="#CBD5E1" />
    </svg>
  );
}
