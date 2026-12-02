export default {
  content: ["./index.html", "./src/**/*.{vue,js,ts,jsx,tsx}"],
  theme: {
    extend: {
      fontFamily: { sans: ['Poppins', 'sans-serif'] },
      colors: {
        primary: '#3b5bdb',
        'primary-dark': '#2f4bc4',
        // overlay dialog sesuai desain Figma (Dialog Hapus / Berhasil / Belum Disimpan)
        scrim: 'rgba(15, 23, 41, 0.45)',
      },
    },
  },
  plugins: [],
}