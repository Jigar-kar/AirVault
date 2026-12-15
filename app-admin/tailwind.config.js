/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      colors: {
        steel: "#202a2d",
        safety: "#e76b32",
        fog: "#edf0ed",
      },
      fontFamily: {
        display: ["Georgia", "serif"],
        sans: ["Trebuchet MS", "Arial", "sans-serif"],
      },
    },
  },
  plugins: [],
};
