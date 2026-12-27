import plugin from "tailwindcss/plugin";

/** @type {import('tailwindcss').Config} */
export default {
  content: ["./index.html", "./src/**/*.{js,ts,jsx,tsx}"],
  theme: {
    extend: {
      colors: {
        dark: "#121212",
        "4B": "#4B4B4B",
        "0B": "#0B0B0B",
        282828: "#282828",
        "8BEBBD": "#8BEBBD",
        f3505a: "#f3505a",
        E79E69: "#E79E69",
        "7D69E7": "#7D69E7",
        "8AD5FF": "#8AD5FF",
        E091CF: "#E091CF",
        FF967F: "#FF967F",
        FD8080: "#FD8080",
        "69E785": "#69E785",
        E76969: "#E76969",
        BEE769: "#BEE769",
        "69E7AA": "#69E7AA",
        "9E91E0": "#9E91E0",
        d9d9d9d9: "#d9d9d9d9",
        "spring-green": {
          50: "#eefff5",
          100: "#d7ffe9",
          200: "#b2ffd5",
          300: "#54ffa4",
          400: "#33f58f",
          500: "#09de6e",
          600: "#01b857",
          700: "#059048",
          800: "#0a713c",
          900: "#0a5d34",
          950: "#00341b",
        },
      },
      backgroundImage: {
        "linear-1":
          "linear-gradient(238deg, rgba(244, 129, 240, 0.07) 0%, rgba(255, 255, 255, 0.07) 100%)",
        "linear-2":
          "linear-gradient(238deg, #01b857 0%, rgba(255, 255, 255, 0.07) 100%)",
      },
      fontFamily: {
        sentic_bold: "Sentic_Bold",
        sentic_light: "Sentic_Light",
        corvetta: "Corvetta",
      },
      fontSize: {
        9: "9px",
        11: "11px",
        13: "13px",
      },
      textShadow: {
        sm: "0 0px 2px var(--tw-shadow-color)",
        DEFAULT: "0px 0px 6px var(--tw-shadow-color)",
        lg: "0 0px 8px var(--tw-shadow-color)",
      },
    },
  },
  plugins: [
    plugin(function ({ addUtilities }) {
      const newUtilities = {
        ".scrollbar-hide::-webkit-scrollbar": { display: "none" },
        ".scrollbar-hide": {
          "scrollbar-width": "none",
          "-ms-overflow-style": "none",
        },
      };
      addUtilities(newUtilities);
    }),
    plugin(function ({ matchUtilities, theme }) {
      matchUtilities(
        {
          "text-shadow": (value) => ({
            textShadow: value,
          }),
        },
        { values: theme("textShadow") }
      );
    }),
  ],
};
