import type { Config } from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{ts,tsx}"],
  theme: {
    extend: {
      colors: {
        brand: {
          navy: "var(--margly-royal-blue)",
          slate: "var(--margly-midnight-slate)",
          orange: "var(--margly-highway-orange)",
          emerald: "var(--margly-emerald)",
          canvas: "var(--margly-pearl-canvas)",
          surface: "var(--margly-surface)",
          border: "var(--margly-border)",
        },
      },
      fontFamily: {
        sans: ["var(--font-sans-main)", "var(--font-devanagari)", "system-ui", "sans-serif"],
        mono: ["var(--font-mono-main)", "ui-monospace", "SFMono-Regular", "monospace"],
      },
    },
  },
  plugins: [],
};

export default config;
