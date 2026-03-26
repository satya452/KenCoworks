export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
    "./components/**/*.{js,ts,jsx,tsx}",
    "./pages/**/*.{js,ts,jsx,tsx}",
    "./App.tsx",
    "./index.tsx",
  ],
  theme: {
    extend: {
      fontFamily: {
        sans: ["Inter", "sans-serif"],
        display: ["Rosehot", "Space Grotesk", "sans-serif"],
      },
      colors: {
        wood: {
          50: "#f7f3f0",
          100: "#efe6e0",
          200: "#dccdc0",
          300: "#c5ae9d",
          400: "#a68571",
          500: "#8c6b5d",
          600: "#705348",
          700: "#5c433b",
          800: "#4a3b32",
          900: "#2c1a11",
        },
        accent: {
          500: "#e07a5f",
          600: "#c56146",
        },
        cream: {
          50: "#fbf8f3",
          100: "#f5efe4",
        },
      },
    },
  },
  plugins: [],
}
