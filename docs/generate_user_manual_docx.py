from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Pt, Inches

APP_NAME = "Petualang Siaga Bumi"
APP_VERSION = "1.0.0+1"
DEVELOPER = "Ramzi Syuhada"
BASE_PATH = r"d:\Flutter\petualangansiagabumi"


def set_default_font(doc: Document) -> None:
    style = doc.styles["Normal"]
    style.font.name = "Times New Roman"
    style._element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    style.font.size = Pt(12)


def add_page_number(paragraph):
    paragraph.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = paragraph.add_run("Halaman ")
    run.font.name = "Times New Roman"
    run.font.size = Pt(10)

    fld_char_begin = OxmlElement("w:fldChar")
    fld_char_begin.set(qn("w:fldCharType"), "begin")

    instr_text = OxmlElement("w:instrText")
    instr_text.set(qn("xml:space"), "preserve")
    instr_text.text = "PAGE"

    fld_char_end = OxmlElement("w:fldChar")
    fld_char_end.set(qn("w:fldCharType"), "end")

    run._r.append(fld_char_begin)
    run._r.append(instr_text)
    run._r.append(fld_char_end)


def add_toc(paragraph):
    run = paragraph.add_run()
    fld_char_begin = OxmlElement("w:fldChar")
    fld_char_begin.set(qn("w:fldCharType"), "begin")

    instr_text = OxmlElement("w:instrText")
    instr_text.set(qn("xml:space"), "preserve")
    instr_text.text = 'TOC \\o "1-3" \\h \\z \\u'

    fld_char_separate = OxmlElement("w:fldChar")
    fld_char_separate.set(qn("w:fldCharType"), "separate")

    hint = OxmlElement("w:t")
    hint.text = "Daftar isi akan muncul setelah field di-update (klik kanan > Update Field)."

    fld_char_end = OxmlElement("w:fldChar")
    fld_char_end.set(qn("w:fldCharType"), "end")

    run._r.append(fld_char_begin)
    run._r.append(instr_text)
    run._r.append(fld_char_separate)
    run._r.append(hint)
    run._r.append(fld_char_end)


def add_heading(doc: Document, text: str, level: int):
    h = doc.add_heading(text, level=level)
    h.style.font.name = "Times New Roman"
    return h


def add_paragraph(doc: Document, text: str):
    p = doc.add_paragraph(text)
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    return p


def add_bullet(doc: Document, text: str):
    p = doc.add_paragraph(text, style="List Bullet")
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY


def add_number(doc: Document, text: str):
    p = doc.add_paragraph(text, style="List Number")
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY


def add_figure(doc: Document, image_path: str, caption: str, width: float = 4.8):
    fig = doc.add_paragraph()
    fig.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = fig.add_run()
    run.add_picture(image_path, width=Inches(width))

    cap = doc.add_paragraph(caption)
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cap.runs[0].italic = True


def build_document() -> Document:
    doc = Document()
    set_default_font(doc)

    section = doc.sections[0]
    section.top_margin = Inches(1)
    section.bottom_margin = Inches(1)
    section.left_margin = Inches(1.1)
    section.right_margin = Inches(1)

    # Cover
    cover = doc.add_paragraph()
    cover.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = cover.add_run("PANDUAN PENGGUNAAN APLIKASI\n")
    run.bold = True
    run.font.size = Pt(20)

    run2 = cover.add_run(f"{APP_NAME.upper()}\n\n")
    run2.bold = True
    run2.font.size = Pt(20)

    run3 = cover.add_run("Dokumen User Manual Profesional\n\n")
    run3.font.size = Pt(14)

    cover.add_run("Program Edukasi Mitigasi Bencana Berbasis Gim\n")
    cover.add_run("Tahun 2026\n\n")
    cover.add_run(f"Versi Aplikasi: {APP_VERSION}\n")
    cover.add_run(f"Pengembang: {DEVELOPER}")

    add_figure(
        doc,
        rf"{BASE_PATH}\assets\game\Logo.png",
        "Gambar 1. Logo Aplikasi Petualang Siaga Bumi",
        width=1.8,
    )

    doc.add_page_break()

    # TOC
    add_heading(doc, "DAFTAR ISI", 1)
    toc_p = doc.add_paragraph()
    add_toc(toc_p)
    doc.add_page_break()

    # 1
    add_heading(doc, "1. INFORMASI UMUM APLIKASI", 1)
    add_paragraph(
        doc,
        f"Aplikasi {APP_NAME} merupakan aplikasi gim pembelajaran yang dirancang untuk mendukung proses edukasi mitigasi bencana secara interaktif. "
        "Aplikasi ini memadukan unsur materi konseptual, aktivitas simulatif, dan evaluasi berbasis kuis dalam satu alur pembelajaran yang terstruktur.",
    )
    add_paragraph(
        doc,
        "Fungsi utama aplikasi adalah menjadi media belajar yang memfasilitasi pengguna untuk memahami jenis bencana, dampak bencana, "
        "langkah mitigasi, tindakan evakuasi, dan pengambilan keputusan saat menghadapi situasi darurat. Melalui pendekatan gamifikasi, "
        "pengguna memperoleh pengalaman belajar yang lebih menarik sekaligus terukur.",
    )
    add_paragraph(
        doc,
        "Tujuan pengembangan aplikasi ini adalah menyediakan sarana edukasi yang adaptif terhadap kebutuhan pembelajaran abad ke-21, "
        "khususnya dalam meningkatkan kesiapsiagaan kebencanaan pada peserta didik. Aplikasi juga ditujukan untuk mendukung guru atau pendamping "
        "dalam menyampaikan materi secara kontekstual.",
    )
    add_paragraph(
        doc,
        "Target pengguna utama adalah siswa pada jenjang pendidikan dasar dan menengah awal, dengan pengguna pendukung berupa guru, orang tua, "
        "atau fasilitator pembelajaran. Konsep umum aplikasi menerapkan pembelajaran bertahap melalui lima POS (pos pembelajaran), dimulai dari "
        "pengenalan materi hingga pengukuran kompetensi akhir.",
    )

    # 2
    add_heading(doc, "2. TUJUAN APLIKASI", 1)
    add_bullet(doc, "Tujuan utama aplikasi adalah meningkatkan pemahaman pengguna terhadap mitigasi bencana melalui pengalaman belajar interaktif.")
    add_bullet(doc, "Manfaat bagi pengguna adalah tersedianya media belajar yang mudah diakses, sistematis, dan memberikan umpan balik langsung.")
    add_bullet(doc, "Kemampuan yang dapat diperoleh pengguna meliputi identifikasi ancaman bencana, analisis dampak, dan pengambilan keputusan yang aman.")
    add_bullet(doc, "Dampak penggunaan aplikasi adalah meningkatnya literasi kebencanaan, kesiapsiagaan personal, serta budaya tangguh bencana di lingkungan belajar.")

    # 3
    add_heading(doc, "3. SPESIFIKASI ALAT YANG DIBUTUHKAN", 1)
    add_paragraph(doc, "Tabel berikut menunjukkan spesifikasi perangkat minimum dan spesifikasi yang direkomendasikan untuk menjalankan aplikasi secara optimal.")

    table = doc.add_table(rows=1, cols=3)
    table.style = "Table Grid"
    hdr = table.rows[0].cells
    hdr[0].text = "Aspek"
    hdr[1].text = "Spesifikasi Minimum"
    hdr[2].text = "Spesifikasi Direkomendasikan"

    specs = [
        ("Sistem Operasi", "Android 8.0 (Oreo)", "Android 11 ke atas"),
        ("Processor", "Quad-core 1.8 GHz", "Octa-core 2.2 GHz atau lebih"),
        ("RAM", "3 GB", "4-6 GB"),
        ("Storage", "Ruang kosong 500 MB", "Ruang kosong 1 GB"),
        ("GPU", "GPU terintegrasi standar", "Adreno/Mali generasi menengah"),
        ("Versi Software", "Flutter runtime sesuai build aplikasi", "Flutter runtime terbaru sesuai rilis"),
        ("Perangkat Pendukung", "Speaker atau headset", "Headset, layar sentuh responsif, dan koneksi internet opsional untuk update"),
    ]

    for row in specs:
        cells = table.add_row().cells
        cells[0].text = row[0]
        cells[1].text = row[1]
        cells[2].text = row[2]

    # 4
    add_heading(doc, "4. UPDATE APLIKASI", 1)
    add_paragraph(doc, "Untuk menjaga stabilitas dan memperoleh fitur terbaru, pengguna disarankan melakukan pembaruan aplikasi secara berkala melalui toko aplikasi resmi.")
    add_number(doc, "Membuka aplikasi toko (Google Play Store/App Store) pada perangkat.")
    add_number(doc, "Mencari aplikasi Petualang Siaga Bumi dan memilih menu Update/Pembaruan.")
    add_number(doc, "Menjalankan proses pembaruan dan menunggu hingga instalasi versi terbaru selesai.")
    add_number(doc, "Memastikan aplikasi berhasil diperbarui dengan memeriksa nomor versi pada menu informasi aplikasi.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Home.jpeg",
        "Gambar 2. Proses Update Aplikasi (Akses Menu dari Halaman Utama)",
    )

    # 5
    add_heading(doc, "5. PEMASANGAN APLIKASI", 1)
    add_paragraph(doc, "Pemasangan aplikasi dilakukan melalui prosedur instalasi standar perangkat bergerak, sebagai berikut.")
    add_number(doc, "Persiapan perangkat: pastikan ruang penyimpanan cukup dan sistem operasi memenuhi spesifikasi minimum.")
    add_number(doc, "Download aplikasi dari sumber resmi sesuai platform perangkat.")
    add_number(doc, "Instal aplikasi dan setujui izin akses yang diperlukan untuk fungsi multimedia.")
    add_number(doc, "Membuka aplikasi pertama kali dan menunggu proses inisialisasi hingga halaman utama tampil.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\game\Logo.png",
        "Gambar 3. Proses Instalasi (Ikon Aplikasi Setelah Terpasang)",
        width=1.8,
    )

    # 6
    add_heading(doc, "6. MENU APLIKASI", 1)
    add_heading(doc, "a. Menu Home", 2)
    add_paragraph(doc, "Menu Home menampilkan peta pembelajaran sebagai pusat navigasi seluruh POS. Pada menu ini pengguna dapat melihat progres level, jumlah heart, dan nilai XP yang telah diperoleh.")

    add_heading(doc, "b. Menu Materi", 2)
    add_paragraph(doc, "Menu Materi menyediakan konten inti kebencanaan dalam bentuk kartu pembelajaran. Pengguna membuka setiap kartu untuk memahami konsep dasar seperti jenis bencana, mitigasi, dan evakuasi.")

    add_heading(doc, "c. Menu Video", 2)
    add_paragraph(doc, "Menu Video berisi materi audiovisual yang memperkuat pemahaman pengguna. Video digunakan sebagai media pengayaan dan dapat diputar ulang sesuai kebutuhan belajar.")

    add_heading(doc, "d. Menu Simulasi", 2)
    add_paragraph(doc, "Menu Simulasi mencakup aktivitas interaktif seperti drag and drop, matching, dan decision scenario. Melalui menu ini pengguna berlatih menerapkan pengetahuan pada konteks situasional.")

    add_heading(doc, "e. Menu Kuis", 2)
    add_paragraph(doc, "Menu Kuis merupakan evaluasi akhir pembelajaran. Pengguna menjawab soal pilihan ganda, kemudian sistem menghitung skor dan menentukan status kelulusan dengan ambang minimal 75%.")

    add_heading(doc, "f. Menu Informasi", 2)
    add_paragraph(doc, "Menu Informasi memuat deskripsi aplikasi, tujuan pengembangan, versi aplikasi, serta identitas pengembang sebagai bentuk dokumentasi produk.")

    # 7
    add_heading(doc, "7. INFORMASI PENGGUNAAN PERANGKAT", 1)
    add_paragraph(doc, "Perangkat utama yang digunakan adalah smartphone atau tablet berbasis Android dengan layar sentuh. Berikut bagian perangkat yang relevan dalam penggunaan aplikasi.")
    add_number(doc, "Layar sentuh: berfungsi untuk navigasi menu, memilih jawaban, dan melakukan interaksi drag and drop.")
    add_number(doc, "Speaker/Headset: berfungsi memutar narasi audio, efek suara, dan materi video pembelajaran.")
    add_number(doc, "Tombol daya: berfungsi menyalakan dan mematikan perangkat sebelum atau sesudah penggunaan aplikasi.")
    add_number(doc, "Koneksi data/Wi-Fi (opsional): digunakan untuk pembaruan aplikasi dari toko aplikasi resmi.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Home.jpeg",
        "Gambar 4. Perangkat Pendukung (Contoh Tampilan pada Smartphone)",
    )

    # 8
    add_heading(doc, "8. TATA CARA PENGGUNAAN APLIKASI", 1)
    add_heading(doc, "A. Memulai Aplikasi", 2)
    add_paragraph(doc, "Pengguna membuka aplikasi dari layar perangkat. Sistem menampilkan splash screen, kemudian secara otomatis mengarahkan pengguna ke halaman utama berupa peta pembelajaran.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Home.jpeg",
        "Gambar 5. Tampilan Menu Home",
    )

    add_heading(doc, "B. Navigasi Menu", 2)
    add_paragraph(doc, "Perpindahan menu dilakukan dengan mengetuk elemen POS yang telah terbuka pada peta. Tombol kembali digunakan untuk kembali ke halaman sebelumnya, sedangkan ikon informasi membuka halaman deskripsi aplikasi.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Home.jpeg",
        "Gambar 6. Navigasi Antar Menu pada Peta Pembelajaran",
    )

    add_heading(doc, "C. Menggunakan Fitur Utama", 2)

    add_heading(doc, "Fitur POS 1 - Materi", 3)
    add_paragraph(doc, "Langkah:")
    add_number(doc, "Pengguna memilih menu POS 1 pada peta pembelajaran.")
    add_number(doc, "Sistem menampilkan daftar kartu materi kebencanaan.")
    add_number(doc, "Pengguna membuka setiap kartu untuk membaca konten dan narasi.")
    add_number(doc, "Sistem memberikan respon berupa penambahan XP dan pembukaan progres tahap berikutnya.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Pos1.jpeg",
        "Gambar 7. Tampilan Menu Materi (POS 1)",
    )

    add_heading(doc, "Fitur POS 2 - Simulasi Drag and Drop", 3)
    add_paragraph(doc, "Langkah:")
    add_number(doc, "Pengguna memilih menu POS 2.")
    add_number(doc, "Sistem menampilkan soal dan objek yang harus dipilah.")
    add_number(doc, "Pengguna menyeret objek ke kategori bencana yang sesuai.")
    add_number(doc, "Sistem memberikan respon benar/salah, memperbarui XP, dan mengurangi heart jika jawaban keliru.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Pos2.jpeg",
        "Gambar 8. Tampilan Menu Simulasi Drag and Drop (POS 2)",
    )

    add_heading(doc, "Fitur POS 3 - Matching", 3)
    add_paragraph(doc, "Langkah:")
    add_number(doc, "Pengguna memilih menu POS 3.")
    add_number(doc, "Sistem menampilkan pasangan komponen bencana dan dampak.")
    add_number(doc, "Pengguna mencocokkan item sesuai relasi yang tepat.")
    add_number(doc, "Sistem memberikan respon visual dan skor berdasarkan kecocokan.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Pos2.jpeg",
        "Gambar 9. Tampilan Interaksi Simulasi (Representasi POS 3)",
    )

    add_heading(doc, "Fitur POS 4 - Decision", 3)
    add_paragraph(doc, "Langkah:")
    add_number(doc, "Pengguna memilih menu POS 4.")
    add_number(doc, "Sistem menampilkan skenario kebencanaan dan opsi tindakan.")
    add_number(doc, "Pengguna melakukan pemilihan tindakan yang dinilai paling aman.")
    add_number(doc, "Sistem memberikan respon berupa validasi pilihan, konsekuensi skor, dan kelanjutan skenario.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Tentang.jpeg",
        "Gambar 10. Tampilan Informasi dan Konteks Pengambilan Keputusan",
    )

    add_heading(doc, "Fitur POS 5 - Kuis", 3)
    add_paragraph(doc, "Langkah:")
    add_number(doc, "Pengguna memilih menu POS 5.")
    add_number(doc, "Sistem menampilkan soal pilihan ganda secara berurutan.")
    add_number(doc, "Pengguna menjawab setiap soal hingga selesai.")
    add_number(doc, "Sistem memberikan respon akhir berupa nilai, status lulus/tidak lulus, serta akses sertifikat bila memenuhi ambang nilai.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Pos2.jpeg",
        "Gambar 11. Tampilan Latihan Evaluasi (Representasi POS 5)",
    )

    add_heading(doc, "D. Menu Video", 2)
    add_paragraph(doc, "Menu video digunakan untuk pengayaan materi pembelajaran berbasis audiovisual. Pengguna dapat menjalankan, menjeda, serta mengulangi pemutaran konten sesuai kebutuhan belajar.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\ppt\BELAJAR SIAGA BENCANA_page-0001.jpg",
        "Gambar 12. Materi Visual Pendukung Menu Video",
    )

    add_heading(doc, "E. Menu Informasi", 2)
    add_paragraph(doc, "Menu informasi menampilkan profil aplikasi, ringkasan tujuan pembelajaran, versi aplikasi, dan identitas pengembang.")
    add_figure(
        doc,
        rf"{BASE_PATH}\assets\screenshot\Tentang.jpeg",
        "Gambar 13. Tampilan Menu Informasi Aplikasi",
    )

    # 9
    add_heading(doc, "9. TENTANG APLIKASI", 1)
    add_paragraph(doc, f"Nama aplikasi: {APP_NAME}")
    add_paragraph(doc, f"Versi aplikasi: {APP_VERSION}")
    add_paragraph(doc, f"Developer: {DEVELOPER}")
    add_paragraph(doc, "Tujuan pengembangan: menyediakan media pembelajaran mitigasi bencana berbasis gim yang sistematis dan interaktif.")
    add_paragraph(doc, "Hak cipta: Seluruh materi, kode, dan aset visual/audio pada aplikasi dilindungi sesuai ketentuan hak cipta yang berlaku.")
    add_paragraph(doc, "Referensi: pedoman mitigasi bencana, kurikulum pembelajaran kebencanaan, dan dokumentasi teknis pengembangan Flutter.")

    add_paragraph(
        doc,
        "Dokumen ini disusun untuk kebutuhan laporan penelitian, publikasi akademik, dan dokumentasi operasional penggunaan aplikasi.",
    )

    # Footer page numbers for each section
    for sec in doc.sections:
        footer = sec.footer
        p = footer.paragraphs[0] if footer.paragraphs else footer.add_paragraph()
        add_page_number(p)

    return doc


def main() -> None:
    doc = build_document()
    out_path = r"d:\\Flutter\\petualangansiagabumi\\docs\\PANDUAN_PENGGUNAAN_APLIKASI_Petualang_Siaga_Bumi.docx"
    doc.save(out_path)
    print(out_path)


if __name__ == "__main__":
    main()
