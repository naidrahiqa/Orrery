// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'Orrery';

  @override
  String get homeAllCaughtUp => 'Semua sudah beres.';

  @override
  String get homeNotifications => 'Notifikasi';

  @override
  String get navHome => 'Beranda';

  @override
  String get navFinance => 'Keuangan';

  @override
  String get navQuickAdd => 'Tambah cepat';

  @override
  String get navAgenda => 'Agenda';

  @override
  String get navOri => 'Ori';

  @override
  String get actionCancel => 'Batal';

  @override
  String get actionSave => 'Simpan';

  @override
  String get actionClose => 'Tutup';

  @override
  String get actionBack => 'Kembali';

  @override
  String get actionUndo => 'Urungkan';

  @override
  String get actionRetry => 'Coba lagi';

  @override
  String get actionSeeAll => 'Lihat semua';

  @override
  String get actionDone => 'Selesai';

  @override
  String get actionEdit => 'Ubah';

  @override
  String get actionDelete => 'Hapus';

  @override
  String get actionReset => 'Atur ulang';

  @override
  String get actionSearch => 'Cari';

  @override
  String get actionContinue => 'Lanjut';

  @override
  String get actionAdd => 'Tambah';

  @override
  String get actionStart => 'Mulai';

  @override
  String get actionOpenSettings => 'Tampilan';

  @override
  String get actionDismiss => 'Tutup';

  @override
  String get amountHidden => 'Nominal disembunyikan';

  @override
  String get privacyShow => 'Tampilkan nominal';

  @override
  String get privacyHide => 'Sembunyikan nominal';

  @override
  String get privacyOn => 'Privasi aktif';

  @override
  String get loadingLabel => 'Memuat…';

  @override
  String get errorGeneric => 'Terjadi kesalahan. Coba lagi.';

  @override
  String get ledgerLoadError => 'Data belum bisa dimuat.';

  @override
  String get comingSoonBadge => 'Segera';

  @override
  String featureUnavailable(String feature) {
    return '$feature belum aktif di tahap migrasi saat ini.';
  }

  @override
  String versionLabel(String version) {
    return 'Orrery V4 · versi $version';
  }

  @override
  String greetingMorning(String name) {
    return 'Selamat pagi, $name!';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Selamat siang, $name!';
  }

  @override
  String greetingEvening(String name) {
    return 'Selamat sore, $name!';
  }

  @override
  String greetingNight(String name) {
    return 'Selamat malam, $name!';
  }

  @override
  String get greetingMorningAnonymous => 'Selamat pagi!';

  @override
  String get greetingAfternoonAnonymous => 'Selamat siang!';

  @override
  String get greetingEveningAnonymous => 'Selamat sore!';

  @override
  String get greetingNightAnonymous => 'Selamat malam!';

  @override
  String get onboardingHeadline => 'Satu tempat untuk uang dan waktumu.';

  @override
  String get onboardingBody =>
      'Atur anggaran harian, kelola jadwal, dan pahami kebiasaanmu bersama Ori.';

  @override
  String get onboardingSample => 'Coba dengan data contoh';

  @override
  String get onboardingLocal => 'Mulai baru';

  @override
  String get onboardingLocalHint =>
      'Data lokal tersimpan di perangkat ini. Data contoh memakai basis data terpisah.';

  @override
  String get onboardingOffline => 'Tanpa akun · data di perangkat';

  @override
  String get onboardingAppearance => 'Tampilan';

  @override
  String get homeAvailableToday => 'Tersedia hari ini';

  @override
  String homeOfBudget(String amount) {
    return 'Dari anggaran $amount';
  }

  @override
  String homeBudgetUsage(String month, String amount) {
    return '$month • $amount terpakai';
  }

  @override
  String get homeBudgetPrompt => 'Atur anggaran harian';

  @override
  String get homeBudgetSetTitle => 'Atur anggaran harian';

  @override
  String get homeBudgetSetBody =>
      'Tentukan batas pengeluaran harian. Ori mengurangkan pengeluaran hari ini dan cadangan agenda yang sedang berjalan.';

  @override
  String get homeBudgetField => 'Anggaran harian';

  @override
  String get homeBudgetInvalid => 'Anggaran harus lebih dari nol.';

  @override
  String get homeAgendaProgress => 'Progres agenda';

  @override
  String homeAgendaDone(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get homeWalletBalance => 'Saldo dompet';

  @override
  String get homeWalletEmpty => 'Belum ada dompet';

  @override
  String get homeWalletAddPrompt => 'Tambah dompet';

  @override
  String homeOriInsightRemaining(int count) {
    return 'Ori: $count agenda lagi hari ini.';
  }

  @override
  String get homeOriInsightAllDone => 'Ori: Semua agenda hari ini beres.';

  @override
  String get homeOriInsightNoAgenda => 'Ori: Belum ada agenda hari ini.';

  @override
  String get homeTodayAgenda => 'Agenda hari ini';

  @override
  String get homeRecentTransactions => 'Transaksi terakhir';

  @override
  String get homeReorder => 'Atur beranda';

  @override
  String get homeReorderHint => 'Tahan dan geser untuk mengubah urutan.';

  @override
  String get homeReorderReset => 'Kembalikan urutan bawaan';

  @override
  String get homeEmptyTitle => 'Mulai dari dompetmu';

  @override
  String get homeEmptyBody =>
      'Tambahkan saldo awal agar Orrery bisa menghitung uang yang tersedia.';

  @override
  String get homeTransactionsEmpty =>
      'Belum ada transaksi. Tekan + untuk mencatat yang pertama.';

  @override
  String get homeAgendaEmpty => 'Belum ada agenda hari ini.';

  @override
  String get sectionBudget => 'Anggaran harian';

  @override
  String get sectionAgendaProgress => 'Progres agenda';

  @override
  String get sectionWallet => 'Saldo dompet';

  @override
  String get sectionOri => 'Wawasan Ori';

  @override
  String get sectionTodayAgenda => 'Agenda hari ini';

  @override
  String get sectionRecent => 'Transaksi terakhir';

  @override
  String get cat_food => 'Makan';

  @override
  String get cat_transport => 'Transportasi';

  @override
  String get cat_shopping => 'Belanja';

  @override
  String get cat_bills => 'Tagihan';

  @override
  String get cat_home => 'Hunian';

  @override
  String get cat_health => 'Kesehatan';

  @override
  String get cat_fun => 'Hiburan';

  @override
  String get cat_other => 'Lainnya';

  @override
  String get cat_salary => 'Gaji';

  @override
  String get cat_bonus => 'Bonus';

  @override
  String get cat_gift => 'Hadiah';

  @override
  String get cat_investment => 'Investasi';

  @override
  String get seed_wallet_cash => 'Tunai';

  @override
  String get seed_agenda_standup => 'Standup pagi';

  @override
  String get seed_agenda_review => 'Review desain';

  @override
  String get seed_agenda_report => 'Kirim laporan';

  @override
  String get seed_agenda_kickoff => 'Presentasi konsep';

  @override
  String get seed_agenda_dinner => 'Makan malam';

  @override
  String get seed_tx_breakfast => 'Sarapan';

  @override
  String get seed_tx_monthly_groceries => 'Belanja bulanan';

  @override
  String get seed_tx_office_lunch => 'Makan siang kantor';

  @override
  String get seed_tx_rent => 'Sewa rumah';

  @override
  String get seed_tx_fuel => 'Bensin';

  @override
  String get seed_tx_public_transport => 'Transportasi umum';

  @override
  String get seed_tx_electricity => 'Tagihan listrik';

  @override
  String get seed_tx_snack => 'Jajan';

  @override
  String get seed_tx_salary => 'Gaji bulanan';

  @override
  String get agendaTitle => 'Agenda';

  @override
  String get agendaSummaryTitle => 'Ringkasan hari ini';

  @override
  String get agendaAllDone => 'Semua beres hari ini';

  @override
  String agendaRemainingMany(int count) {
    return 'Tersisa $count kegiatan';
  }

  @override
  String get agendaRemainingOne => 'Tersisa satu kegiatan';

  @override
  String agendaProgressCount(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get agendaStart => 'Mulai fokus';

  @override
  String get agendaPause => 'Tunda dulu';

  @override
  String get agendaComplete => 'Selesaikan';

  @override
  String get agendaEmpty => 'Belum ada agenda hari ini.';

  @override
  String get agendaEmptyHint => 'Tambahkan agenda pertama untuk hari ini.';

  @override
  String get agendaAdd => 'Tambah agenda';

  @override
  String get agendaTitleLabel => 'Nama agenda';

  @override
  String get agendaTimeLabel => 'Jam (HH:mm)';

  @override
  String get agendaTimeInvalid => 'Gunakan format jam 24 jam, misalnya 19:00.';

  @override
  String agendaEstimateShort(String amount) {
    return 'Estimasi $amount';
  }

  @override
  String get agendaEstimateField => 'Estimasi biaya';

  @override
  String get agendaWalletRequired =>
      'Pilih dompet untuk agenda dengan estimasi.';

  @override
  String get agendaWalletNone => 'Tanpa dompet';

  @override
  String agendaReserved(String amount) {
    return 'Dicadangkan $amount';
  }

  @override
  String get agendaStagePlanned => 'Rencana';

  @override
  String get agendaStageRunning => 'Berjalan';

  @override
  String get agendaStageDone => 'Selesai';

  @override
  String get agendaStageCancelled => 'Dibatalkan';

  @override
  String get agendaCategoryPersonal => 'Pribadi';

  @override
  String get agendaCategoryWork => 'Kerja';

  @override
  String get agendaModeNew => 'Catat pengeluaran aktual';

  @override
  String get agendaPaymentTitle => 'Selesaikan agenda';

  @override
  String agendaPaymentBody(String title) {
    return 'Catat pengeluaran aktual untuk “$title”.';
  }

  @override
  String get agendaActualLabel => 'Nominal aktual';

  @override
  String get agendaUseExisting => 'Tautkan transaksi yang sudah dicatat';

  @override
  String get agendaMarkDoneNoPay => 'Selesaikan tanpa mencatat pengeluaran';

  @override
  String get agendaReserveNote =>
      'Anggaran hari ini dicadangkan sebesar estimasi.';

  @override
  String get agendaRunningHint => 'Sedang berjalan';

  @override
  String get agendaTitleRequired => 'Nama agenda wajib diisi.';

  @override
  String get agendaWalletMissing => 'Dompet untuk agenda ini tidak ditemukan.';

  @override
  String get quickAddTitle => 'Tambah cepat';

  @override
  String get quickAddAiHint => 'Coba “kopi 25rb” atau “gaji 5jt”';

  @override
  String get quickAddTabType => 'Ketik';

  @override
  String get quickAddTabVoice => 'Suara';

  @override
  String get quickAddTabScan => 'Pindai';

  @override
  String get quickAddTabManual => 'Manual';

  @override
  String get quickAddManualHint => 'Pilih jenis catatan di bawah.';

  @override
  String get quickAddVoiceUnavailable =>
      'Input suara belum tersedia. Gunakan Ketik atau Manual.';

  @override
  String get quickAddScanUnavailable =>
      'Pemindaian struk belum tersedia. Gunakan Ketik atau Manual.';

  @override
  String get quickAddAiUnavailable =>
      'Nominal tidak ditemukan di teks itu. Tambahkan nominal, misalnya “kopi 25rb”.';

  @override
  String get quickAddExpense => 'Pengeluaran';

  @override
  String get quickAddIncome => 'Pemasukan';

  @override
  String get quickAddTransfer => 'Transfer';

  @override
  String get quickAddAgenda => 'Agenda';

  @override
  String get quickAddInvestment => 'Investasi';

  @override
  String get quickAddTradingJournal => 'Jurnal trading';

  @override
  String get quickAddHabit => 'Kebiasaan';

  @override
  String get quickAddDebt => 'Utang';

  @override
  String get quickAddSavings => 'Tabungan';

  @override
  String get quickAddAskOri => 'Tanya Ori';

  @override
  String quickAddUnavailableTitle(String feature) {
    return '$feature segera hadir';
  }

  @override
  String get quickAddUnavailableBody =>
      'Fitur ini belum aktif di tahap migrasi saat ini.';

  @override
  String get composerExpenseTitle => 'Catat pengeluaran';

  @override
  String get composerIncomeTitle => 'Catat pemasukan';

  @override
  String get composerAmountLabel => 'Nominal';

  @override
  String get composerTitleLabel => 'Untuk apa?';

  @override
  String get composerTitleHint => 'Nama transaksi';

  @override
  String get composerTitleRequired => 'Nama transaksi wajib diisi.';

  @override
  String get composerAmountRequired => 'Masukkan nominal lebih dari nol.';

  @override
  String get composerAmountTooLarge => 'Nominal terlalu besar.';

  @override
  String get composerCategoryLabel => 'Kategori';

  @override
  String get composerWalletLabel => 'Dompet';

  @override
  String get composerDateLabel => 'Tanggal';

  @override
  String get composerMoreDetails => 'Detail lainnya';

  @override
  String get composerNoteLabel => 'Catatan';

  @override
  String get composerNoteHint => 'Opsional';

  @override
  String get composerSaveExpense => 'Simpan pengeluaran';

  @override
  String get composerSaveIncome => 'Simpan pemasukan';

  @override
  String get composerKeyDelete => 'Hapus angka';

  @override
  String get composerSelectWallet => 'Pilih dompet';

  @override
  String get composerNoWalletTitle => 'Belum ada dompet';

  @override
  String get composerNoWalletBody =>
      'Tambahkan dompet terlebih dahulu di halaman Keuangan.';

  @override
  String get composerGoToFinance => 'Buka Keuangan';

  @override
  String get composerSavedExpense => 'Pengeluaran disimpan';

  @override
  String get composerSavedIncome => 'Pemasukan disimpan';

  @override
  String get composerDuplicateTitle => 'Transaksi mungkin sama';

  @override
  String composerDuplicateBody(String title, String amount) {
    return 'Sudah ada “$title” sebesar $amount hari ini. Tetap simpan?';
  }

  @override
  String get composerSaveAnyway => 'Tetap simpan';

  @override
  String get composerInsufficient =>
      'Saldo dompet tidak cukup untuk pengeluaran ini.';

  @override
  String get composerDatePick => 'Pilih tanggal';

  @override
  String get financeTitle => 'Keuangan';

  @override
  String get financeTotalBalance => 'Total saldo';

  @override
  String get financeIncome => 'Pemasukan';

  @override
  String get financeExpense => 'Pengeluaran';

  @override
  String get financePeriodPrev => 'Bulan sebelumnya';

  @override
  String get financePeriodNext => 'Bulan berikutnya';

  @override
  String get financeCashflow => 'Arus kas';

  @override
  String get financeShortcutTransfer => 'Transfer';

  @override
  String get financeShortcutBudget => 'Anggaran';

  @override
  String get financeShortcutStatistics => 'Statistik';

  @override
  String get financeShortcutInvestments => 'Investasi';

  @override
  String get financeWallets => 'Dompet';

  @override
  String financeWalletCount(String current, int total) {
    return 'Dompet $current dari $total';
  }

  @override
  String get financeAddWallet => 'Tambah dompet';

  @override
  String get financeWalletName => 'Nama dompet';

  @override
  String get financeWalletOpening => 'Saldo awal';

  @override
  String get financeWalletType => 'Jenis dompet';

  @override
  String get financeWalletTypeBank => 'Bank';

  @override
  String get financeWalletTypeEwallet => 'Dompet digital';

  @override
  String get financeWalletTypeCash => 'Tunai';

  @override
  String get financeWalletNameRequired => 'Nama dompet wajib diisi.';

  @override
  String get financeWalletOpeningInvalid => 'Saldo awal tidak boleh negatif.';

  @override
  String get financeWalletOpeningTooLarge => 'Saldo awal terlalu besar.';

  @override
  String get financeEmptyTitle => 'Belum ada dompet';

  @override
  String get financeEmptyBody =>
      'Tambahkan dompet pertama untuk mulai mencatat.';

  @override
  String get financeNoTransactions => 'Belum ada transaksi di bulan ini.';

  @override
  String get financeSearchHint => 'Cari transaksi…';

  @override
  String get financeSearchClear => 'Hapus pencarian';

  @override
  String get financeSearchEmpty => 'Tidak ada transaksi yang cocok.';

  @override
  String get financeBucket1 => '1-7';

  @override
  String get financeBucket2 => '8-14';

  @override
  String get financeBucket3 => '15-21';

  @override
  String get financeBucket4 => '22-akhir';

  @override
  String financeCashflowSemantics(
    String bucket,
    String income,
    String expense,
  ) {
    return '$bucket: pemasukan $income, pengeluaran $expense';
  }

  @override
  String get entryDetailTitle => 'Detail transaksi';

  @override
  String get entryVoidAction => 'Batalkan transaksi';

  @override
  String get entryVoidedNote =>
      'Transaksi ini sudah dibatalkan dan tidak dihitung dalam saldo atau anggaran.';

  @override
  String get entryVoided => 'Transaksi dibatalkan';

  @override
  String get entryRestoreAction => 'Pulihkan transaksi';

  @override
  String get entryRestored => 'Transaksi dipulihkan';

  @override
  String get entryVoidBlocked =>
      'Transaksi ini tertaut ke agenda selesai dan tidak bisa dibatalkan di sini.';

  @override
  String get entryVoidConfirmTitle => 'Batalkan transaksi ini?';

  @override
  String get entryVoidConfirmBody =>
      'Transaksi ini tidak akan dihitung dalam saldo dan anggaran.';

  @override
  String get entryVoidConfirmYes => 'Ya, batalkan';

  @override
  String get oriTitle => 'Ori';

  @override
  String get oriHowCanIHelp => 'Ada yang bisa kubantu?';

  @override
  String get oriTodayTitle => 'Hari ini';

  @override
  String get oriScheduleDinner => 'Atur makan malam';

  @override
  String get oriGreeting => 'Halo, aku Ori.';

  @override
  String get oriBody =>
      'Aku bantu kamu memahami uang dan waktu. Tanya apa saja, atau pilih salah satu ide di bawah.';

  @override
  String get oriLocalMode => 'Mode lokal · AI cloud nonaktif';

  @override
  String get oriPhaseNote =>
      'AI cloud bersifat opsional — tambahkan API key provider gratis di pengaturan Ori. Tanpa key, wawasan tetap dihitung di perangkat ini.';

  @override
  String get oriSuggestionBudget => 'Sisa anggaran';

  @override
  String get oriSuggestionSpending => 'Pengeluaran';

  @override
  String get oriSuggestionAgenda => 'Agenda berikutnya';

  @override
  String get oriPromptAgenda => 'Apa agenda berikutnya?';

  @override
  String get oriPromptSpending => 'Ke mana uang saya bulan ini?';

  @override
  String get oriPromptBudget => 'Berapa sisa anggaran hari ini?';

  @override
  String get oriAskHint => 'Tanya Ori…';

  @override
  String get oriSend => 'Kirim pesan';

  @override
  String get oriSpentToday => 'Terpakai hari ini';

  @override
  String get oriReserved => 'Dicadangkan';

  @override
  String oriReplyBudget(String amount, String spent, String reserved) {
    return 'Sisa anggaran hari ini $amount ($spent terpakai, $reserved dicadangkan).';
  }

  @override
  String oriReplySpending(
    String amount,
    String category,
    String categoryAmount,
  ) {
    return 'Bulan ini kamu sudah mengeluarkan $amount. Kategori terbesar adalah $category ($categoryAmount).';
  }

  @override
  String get oriReplySpendingEmpty =>
      'Belum ada pengeluaran yang tercatat bulan ini.';

  @override
  String oriReplyAgenda(String time, String title) {
    return 'Agenda berikutnya $title pukul $time.';
  }

  @override
  String get oriReplyAgendaNone => 'Tidak ada agenda tersisa hari ini.';

  @override
  String oriReplyFallback(String amount, int done, int total) {
    return 'Aku belum bisa menjawab pertanyaan bebas tanpa AI cloud. Ringkasan hari ini: tersedia $amount, $done dari $total agenda selesai.';
  }

  @override
  String get oriUserLabel => 'Kamu';

  @override
  String get oriAssistantLabel => 'Ori';

  @override
  String get appearanceTitle => 'Tampilan';

  @override
  String get appearanceTheme => 'Tema';

  @override
  String get themeSolar => 'Solar';

  @override
  String get themeLunar => 'Lunar';

  @override
  String get themeAmoled => 'AMOLED';

  @override
  String get themeSystem => 'Ikuti sistem';

  @override
  String get appearanceAccent => 'Warna aksen';

  @override
  String get accentViolet => 'Ungu';

  @override
  String get accentOcean => 'Biru laut';

  @override
  String get accentForest => 'Hijau hutan';

  @override
  String get accentOrange => 'Oranye';

  @override
  String get appearanceDynamicColor => 'Warna dinamis';

  @override
  String get appearanceDynamicUnsupported => 'Tidak didukung di perangkat ini';

  @override
  String get appearanceLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Ikuti sistem';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get appearanceMotion => 'Gerakan';

  @override
  String get motionFull => 'Penuh';

  @override
  String get motionReduced => 'Dikurangi';

  @override
  String get appearanceTextScale => 'Ukuran teks';

  @override
  String get textScaleNormal => 'Normal';

  @override
  String get textScaleLarge => 'Besar · 1,3×';

  @override
  String get textScaleExtraLarge => 'Sangat besar · 1,6×';

  @override
  String get textScaleHuge => 'Maksimum · 2×';

  @override
  String get appearanceHaptics => 'Getaran';

  @override
  String get hapticsOff => 'Mati';

  @override
  String get hapticsLight => 'Ringan';

  @override
  String get hapticsFull => 'Penuh';

  @override
  String get appearancePreview => 'Pratinjau langsung';

  @override
  String get amountMasked => 'Rp••••••';

  @override
  String get budgetBreakdownTitle => 'Rincian anggaran';

  @override
  String get budgetSpentToday => 'Terpakai hari ini';

  @override
  String get budgetReserved => 'Dicadangkan untuk agenda';

  @override
  String get budgetAvailable => 'Tersedia';

  @override
  String get budgetEdit => 'Ubah anggaran';

  @override
  String get entryVoidedBadge => 'Dibatalkan';

  @override
  String get composerUndone => 'Transaksi diurungkan';

  @override
  String get agendaEstimateInvalid =>
      'Estimasi harus berupa nominal yang valid.';

  @override
  String get agendaNoExisting =>
      'Belum ada pengeluaran yang cocok dari dompet ini hari ini.';

  @override
  String get agendaCompletedToast => 'Agenda selesai';

  @override
  String get oriReplyBudgetUnset =>
      'Kamu belum mengatur anggaran harian. Atur di Beranda untuk melihat sisa hari ini.';

  @override
  String get walletColorLabel => 'Warna kartu';

  @override
  String get walletColorOcean => 'Laut';

  @override
  String get walletColorViolet => 'Ungu';

  @override
  String get walletColorForest => 'Hutan';

  @override
  String get walletColorSunset => 'Senja';

  @override
  String get composerDetailsOpen => 'Sembunyikan detail';

  @override
  String get homeReorderSection => 'Urutan bagian';

  @override
  String get errorAgendaState =>
      'Agenda sudah berubah. Muat ulang lalu coba lagi.';

  @override
  String get errorWalletNotFound => 'Dompet tidak ditemukan.';

  @override
  String get errorEntryNotFound => 'Transaksi tidak ditemukan.';

  @override
  String get errorInvalidAmount => 'Nominal tidak valid.';

  @override
  String get errorInvalidEntry => 'Data transaksi tidak lengkap.';

  @override
  String get errorAgendaLinkedEntry => 'Transaksi ini sudah tertaut ke agenda.';

  @override
  String get errorAgendaNotRunning =>
      'Agenda belum dimulai atau sudah selesai.';

  @override
  String get errorExistingEntryInvalid =>
      'Transaksi yang ditautkan harus pengeluaran di hari yang sama dari dompet agenda.';

  @override
  String get errorNoWalletForAgenda =>
      'Pilih dompet untuk agenda ini terlebih dahulu.';

  @override
  String get cat_transfer => 'Transfer';

  @override
  String get transferTitle => 'Transfer';

  @override
  String get transferOutTitle => 'Transfer keluar';

  @override
  String get transferInTitle => 'Transfer masuk';

  @override
  String get transferFromLabel => 'Dari';

  @override
  String get transferToLabel => 'Ke';

  @override
  String get transferNoteLabel => 'Catatan';

  @override
  String get transferNoteHint => 'Opsional';

  @override
  String get transferSave => 'Simpan transfer';

  @override
  String get transferSaved => 'Transfer tersimpan';

  @override
  String get transferSameWallet => 'Pilih dua dompet yang berbeda.';

  @override
  String get transferInsufficient => 'Saldo dompet sumber tidak cukup.';

  @override
  String get transferSwap => 'Tukar dompet';

  @override
  String get statisticsTitle => 'Statistik';

  @override
  String get statisticsNet => 'Bersih bulan ini';

  @override
  String get statisticsByCategory => 'Pengeluaran per kategori';

  @override
  String get statisticsByCategoryEmpty => 'Belum ada pengeluaran bulan ini.';

  @override
  String get statisticsDaily => 'Pengeluaran harian';

  @override
  String get statisticsDailyEmpty =>
      'Grafik akan muncul setelah kamu mencatat transaksi.';

  @override
  String statisticsPeakDay(String day, String amount) {
    return 'Hari tertinggi: $day · $amount';
  }

  @override
  String get statisticsNoSpending => 'Belum ada pengeluaran tercatat.';

  @override
  String statisticsAveragePerDay(String amount) {
    return 'Rata-rata per hari aktif: $amount';
  }

  @override
  String statisticsTransactionCount(int count) {
    return '$count transaksi';
  }

  @override
  String get quickAddMore => 'Lainnya';

  @override
  String get statisticsSpending => 'Pengeluaran';

  @override
  String get seed_savings_emergency => 'Dana darurat';

  @override
  String get seed_savings_holiday => 'Dana liburan';

  @override
  String get seed_debt_laptop => 'Cicilan laptop';

  @override
  String get seed_debt_laptop_note => 'Dibayar bulanan';

  @override
  String get seed_debt_friend => 'Pinjaman Adit';

  @override
  String get seed_habit_water => 'Minum air';

  @override
  String get seed_habit_exercise => 'Olahraga';

  @override
  String get seed_investment_bbca => 'Saham BBCA';

  @override
  String get seed_investment_fund => 'Reksa dana pasar uang';

  @override
  String get seed_investment_gold => 'Emas digital';

  @override
  String planDeleteConfirmTitle(String name) {
    return 'Hapus $name?';
  }

  @override
  String get planDeleteConfirmBody => 'Tindakan ini tidak bisa dibatalkan.';

  @override
  String get planInvalidName => 'Masukkan nama.';

  @override
  String get planInvalidAmount => 'Masukkan nominal yang valid.';

  @override
  String get planAmountTooLarge => 'Nominal terlalu besar.';

  @override
  String get planOptionalHint => 'Opsional';

  @override
  String get planDeletedToast => 'Dihapus';

  @override
  String get savingsTitle => 'Tabungan';

  @override
  String get savingsTotalSaved => 'Total tabungan';

  @override
  String savingsTotalTarget(String amount) {
    return 'dari target $amount';
  }

  @override
  String savingsGoalCount(int count) {
    return '$count tujuan';
  }

  @override
  String get savingsEmptyTitle => 'Belum ada tujuan tabungan';

  @override
  String get savingsEmptyBody =>
      'Buat tujuan lalu tambahkan dana sedikit demi sedikit.';

  @override
  String get savingsAddTitle => 'Tujuan tabungan baru';

  @override
  String get savingsNameLabel => 'Nama tujuan';

  @override
  String get savingsNameHint => 'Dana darurat';

  @override
  String get savingsTargetLabel => 'Nominal target';

  @override
  String get savingsInitialLabel => 'Sudah terkumpul';

  @override
  String get savingsAddFunds => 'Tambah dana';

  @override
  String savingsDepositTitle(String name) {
    return 'Tambah ke $name';
  }

  @override
  String get savingsDepositField => 'Nominal';

  @override
  String get savingsDeposited => 'Dana ditambahkan';

  @override
  String savingsProgressLabel(String saved, String target) {
    return '$saved dari $target';
  }

  @override
  String savingsPercent(int percent) {
    return '$percent%';
  }

  @override
  String get savingsInitialTooHigh =>
      'Jumlah terkumpul tidak boleh melebihi target.';

  @override
  String get debtsTitle => 'Utang';

  @override
  String get debtsOwedByMe => 'Saya utang';

  @override
  String get debtsOwedToMe => 'Piutang';

  @override
  String get debtsNetLabel => 'Posisi bersih';

  @override
  String get debtsEmptyTitle => 'Belum ada utang tercatat';

  @override
  String get debtsEmptyBody => 'Catat utangmu dan utang orang lain kepadamu.';

  @override
  String get debtsAddTitle => 'Catat utang';

  @override
  String get debtsNameLabel => 'Nama';

  @override
  String get debtsNameHint => 'Cicilan laptop';

  @override
  String get debtsDirectionLabel => 'Jenis';

  @override
  String get debtsTotalLabel => 'Total nominal';

  @override
  String get debtsNoteLabel => 'Catatan';

  @override
  String debtsPaidLabel(String paid, String total) {
    return '$paid dari $total terbayar';
  }

  @override
  String debtsRemaining(String amount) {
    return 'Sisa $amount';
  }

  @override
  String get debtsRecordPayment => 'Catat bayar';

  @override
  String debtsPaymentTitle(String name) {
    return 'Pembayaran $name';
  }

  @override
  String get debtsPaymentField => 'Nominal bayar';

  @override
  String get debtsPaymentWallet => 'Hubungkan ke dompet';

  @override
  String get debtsPaymentNoWallet => 'Tanpa dompet';

  @override
  String get debtsPaymentTooLarge => 'Pembayaran melebihi sisa utang.';

  @override
  String get debtsPaymentRecorded => 'Pembayaran dicatat';

  @override
  String get debtsSettledBadge => 'Lunas';

  @override
  String get habitsTitle => 'Kebiasaan';

  @override
  String habitsTodayProgress(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get habitsEmptyTitle => 'Belum ada kebiasaan';

  @override
  String get habitsEmptyBody =>
      'Tambah kebiasaan dan centang tiap hari untuk membangun streak.';

  @override
  String get habitsAddTitle => 'Kebiasaan baru';

  @override
  String get habitsNameLabel => 'Nama kebiasaan';

  @override
  String get habitsNameHint => 'Minum air';

  @override
  String get habitsColorLabel => 'Warna';

  @override
  String habitsStreak(int count) {
    return 'Streak $count hari';
  }

  @override
  String get habitsStreakZero => 'Belum ada streak';

  @override
  String get habitsDoneToday => 'Selesai hari ini';

  @override
  String get habitsNotDoneToday => 'Belum selesai hari ini';

  @override
  String habitsCheckDay(String habit, String day) {
    return 'Ubah $habit untuk $day';
  }

  @override
  String get investmentsTitle => 'Investasi';

  @override
  String get investmentsPortfolioValue => 'Nilai portofolio';

  @override
  String get investmentsInvested => 'Modal';

  @override
  String get investmentsReturn => 'Imbal hasil';

  @override
  String get investmentsAllocation => 'Alokasi';

  @override
  String get investmentsEmptyTitle => 'Belum ada investasi';

  @override
  String get investmentsEmptyBody =>
      'Tambah kepemilikan untuk melacak modal, nilai, dan imbal hasil.';

  @override
  String get investmentsAddTitle => 'Investasi baru';

  @override
  String get investmentsNameLabel => 'Nama aset';

  @override
  String get investmentsNameHint => 'Saham BBCA';

  @override
  String get investmentsTypeLabel => 'Jenis aset';

  @override
  String get investmentsCostLabel => 'Nominal modal';

  @override
  String get investmentsValueLabel => 'Nilai sekarang';

  @override
  String get investmentsNoteLabel => 'Catatan';

  @override
  String get investmentsUpdateValue => 'Perbarui nilai';

  @override
  String investmentsUpdateTitle(String name) {
    return 'Perbarui $name';
  }

  @override
  String get investmentsValueUpdated => 'Nilai diperbarui';

  @override
  String get investmentTypeStock => 'Saham';

  @override
  String get investmentTypeFund => 'Reksa dana';

  @override
  String get investmentTypeBond => 'Obligasi';

  @override
  String get investmentTypeGold => 'Emas';

  @override
  String get investmentTypeCrypto => 'Kripto';

  @override
  String get investmentTypeOther => 'Lainnya';

  @override
  String investmentsOfPortfolio(int percent) {
    return '$percent% portofolio';
  }

  @override
  String get tradingTitle => 'Jurnal trading';

  @override
  String get tradingRealizedPnl => 'P&L terealisasi';

  @override
  String get tradingWinRate => 'Rasio menang';

  @override
  String get tradingOpenTrades => 'Terbuka';

  @override
  String get tradingClosedTrades => 'Ditutup';

  @override
  String tradingWinRateValue(int rate) {
    return '$rate%';
  }

  @override
  String get tradingEmptyTitle => 'Belum ada trade tercatat';

  @override
  String get tradingEmptyBody => 'Catat entri dan tutup untuk melihat P&L.';

  @override
  String get tradingAddTitle => 'Trade baru';

  @override
  String get tradingSymbolLabel => 'Simbol';

  @override
  String get tradingSymbolHint => 'BBCA';

  @override
  String get tradingDirectionLabel => 'Arah';

  @override
  String get tradingDirectionLong => 'Long';

  @override
  String get tradingDirectionShort => 'Short';

  @override
  String get tradingQuantityLabel => 'Jumlah';

  @override
  String get tradingEntryLabel => 'Harga masuk';

  @override
  String get tradingExitLabel => 'Harga keluar';

  @override
  String get tradingFeeLabel => 'Biaya';

  @override
  String get tradingNoteLabel => 'Catatan';

  @override
  String get tradingOpenBadge => 'Terbuka';

  @override
  String get tradingClosedBadge => 'Ditutup';

  @override
  String get tradingCloseAction => 'Tutup trade';

  @override
  String tradingCloseTitle(String symbol) {
    return 'Tutup $symbol';
  }

  @override
  String get tradingClosedToast => 'Trade ditutup';

  @override
  String tradingEntrySummary(String qty, String price) {
    return '$qty @ $price';
  }

  @override
  String tradingExitSummary(String price) {
    return 'Keluar $price';
  }

  @override
  String get tradingNotClosed => 'Belum ditutup';

  @override
  String get tradingQuantityInvalid => 'Jumlah harus lebih dari nol.';

  @override
  String get tradingSymbolRequired => 'Masukkan simbol.';

  @override
  String get tradingInvalidPrice => 'Masukkan harga yang valid.';

  @override
  String get planSavedToast => 'Tersimpan';

  @override
  String investmentsReturnValue(String amount, String percent) {
    return '$amount ($percent)';
  }

  @override
  String get debtsRemainingLabel => 'Sisa';

  @override
  String get habitsTodayLabel => 'Hari ini';

  @override
  String get budgetTitle => 'Anggaran';

  @override
  String get budgetMonthPrev => 'Bulan sebelumnya';

  @override
  String get budgetMonthNext => 'Bulan berikutnya';

  @override
  String get budgetUsedLabel => 'Terpakai';

  @override
  String get budgetAvailableLabel => 'Masih tersedia';

  @override
  String budgetOfTotal(String amount) {
    return 'Dari $amount';
  }

  @override
  String get budgetCategoriesTitle => 'Kategori';

  @override
  String get budgetEditAction => 'Edit';

  @override
  String get budgetCreateAction => 'Buat anggaran';

  @override
  String get budgetEmptyTitle => 'Belum ada anggaran bulan ini';

  @override
  String get budgetEmptyBody =>
      'Atur batas bulanan dan bagi ke kategori agar pengeluaran lebih terkendali.';

  @override
  String get budgetEditorTitleNew => 'Buat anggaran';

  @override
  String get budgetEditorTitleEdit => 'Edit anggaran';

  @override
  String get budgetEditorMonth => 'Bulan';

  @override
  String get budgetEditorTotal => 'Anggaran total';

  @override
  String get budgetEditorTotalInvalid => 'Masukkan total lebih dari nol.';

  @override
  String get budgetEditorAllocations => 'Batas per kategori';

  @override
  String get budgetEditorAllocationsOver =>
      'Batas kategori tidak boleh melebihi total anggaran.';

  @override
  String get budgetEditorSave => 'Simpan anggaran';

  @override
  String get budgetEditorWarnings => 'Peringatan';

  @override
  String get budgetEditorWarn80 => 'Peringatkan saat 80%';

  @override
  String get budgetEditorWarnLimit => 'Peringatkan saat mencapai batas';

  @override
  String get budgetEditorDelete => 'Hapus anggaran';

  @override
  String get budgetSavedToast => 'Anggaran tersimpan';

  @override
  String get budgetDeletedToast => 'Anggaran dihapus';

  @override
  String budgetOverBy(String amount) {
    return 'Melebihi $amount';
  }

  @override
  String budgetRemaining(String amount) {
    return 'Sisa $amount';
  }

  @override
  String budgetCategorySpentOf(String spent, String limit) {
    return '$spent dari $limit';
  }

  @override
  String get budgetViewBills => 'Tagihan mendatang';

  @override
  String get budgetViewWishlist => 'Daftar keinginan';

  @override
  String get budgetOverviewLabel => 'Ringkasan bulanan';

  @override
  String get budgetSpentThisMonth => 'Pengeluaran bulan ini';

  @override
  String get billsTitle => 'Tagihan';

  @override
  String get billsUpcomingTitle => 'Tagihan mendatang';

  @override
  String get billsDueThisMonth => 'Jatuh tempo bulan ini';

  @override
  String billsRemainingMonth(String month) {
    return 'Sisa $month';
  }

  @override
  String billsPaidOfTotal(String paid, String total) {
    return '$paid dari $total';
  }

  @override
  String get billsUnpaidSection => 'Belum dibayar';

  @override
  String get billsPaidSection => 'Lunas';

  @override
  String get billsAddTitle => 'Tagihan baru';

  @override
  String get billsEditTitle => 'Edit tagihan';

  @override
  String get billsEmptyTitle => 'Belum ada tagihan';

  @override
  String get billsEmptyBody =>
      'Tambahkan tagihan berulang agar jatuh tempo dan pembayaran tercatat rapi.';

  @override
  String get billsNameLabel => 'Nama';

  @override
  String get billsNameRequired => 'Masukkan nama.';

  @override
  String get billsAmountLabel => 'Nominal';

  @override
  String get billsAmountInvalid => 'Masukkan nominal yang valid.';

  @override
  String get billsDueDayLabel => 'Tanggal jatuh tempo';

  @override
  String get billsDueDayInvalid => 'Pilih tanggal antara 1 dan 31.';

  @override
  String get billsRepeatLabel => 'Ulangi';

  @override
  String get billsRepeatMonthly => 'Setiap bulan';

  @override
  String get billsWalletLabel => 'Dompet';

  @override
  String get billsNoWallet => 'Tanpa dompet';

  @override
  String get billsWalletRequired => 'Pilih dompet untuk pembayaran.';

  @override
  String get billsReminderLabel => 'Pengingat';

  @override
  String get billsReminderSameDay => 'Hari yang sama';

  @override
  String billsReminderDays(int days) {
    return '$days hari sebelumnya';
  }

  @override
  String billsReminderLabelDays(int days) {
    return 'Ingatkan $days hari sebelumnya';
  }

  @override
  String get billsSave => 'Simpan tagihan';

  @override
  String get billsSavedToast => 'Tagihan tersimpan';

  @override
  String get billsDeletedToast => 'Tagihan dihapus';

  @override
  String get billsPayAction => 'Tandai sudah dibayar';

  @override
  String get billsPayConfirmTitle => 'Catat pembayaran?';

  @override
  String get billsPayConfirmBody =>
      'Pastikan kamu sudah membayar. Orrery hanya mencatat transaksi.';

  @override
  String get billsPayConfirmAction => 'Ya, sudah dibayar';

  @override
  String get billsPaymentRecorded => 'Pembayaran dicatat';

  @override
  String get billsPaidBadge => 'Lunas';

  @override
  String get billsUnpaidBadge => 'Belum dibayar';

  @override
  String get billsOverdueBadge => 'Terlambat';

  @override
  String billsDueOn(String date) {
    return 'Jatuh tempo $date';
  }

  @override
  String get billsNoBillsMonth => 'Tidak ada tagihan bulan ini.';

  @override
  String billsOverBudgetNote(String amount) {
    return 'Jika dibayar sekarang, anggaran tagihan akan terlampaui $amount.';
  }

  @override
  String get billsEditAction => 'Edit tagihan';

  @override
  String get billsAddAction => 'Tambah tagihan';

  @override
  String get billsPaymentDetailTitle => 'Rincian pembayaran';

  @override
  String billsPayFromWallet(String wallet) {
    return 'Bayar dari $wallet';
  }

  @override
  String get wishlistTitle => 'Daftar keinginan';

  @override
  String get wishlistToBuy => 'Ingin dibeli';

  @override
  String get wishlistAddTitle => 'Tambah barang';

  @override
  String get wishlistEditTitle => 'Edit barang';

  @override
  String get wishlistNameLabel => 'Nama';

  @override
  String get wishlistNameRequired => 'Masukkan nama.';

  @override
  String get wishlistPriceLabel => 'Harga';

  @override
  String get wishlistPriceInvalid => 'Masukkan harga yang valid.';

  @override
  String get wishlistSave => 'Simpan barang';

  @override
  String get wishlistSavedToast => 'Barang tersimpan';

  @override
  String get wishlistDeletedToast => 'Barang dihapus';

  @override
  String get wishlistEmptyTitle => 'Daftar keinginan masih kosong';

  @override
  String get wishlistEmptyBody =>
      'Tambahkan barang yang sedang dipertimbangkan dan lihat dampaknya ke anggaran sebelum membeli.';

  @override
  String get wishlistSimulationTitle => 'Simulasi pembelian';

  @override
  String get wishlistAvailableNow => 'Sisa sekarang';

  @override
  String get wishlistAfterPurchase => 'Setelah beli';

  @override
  String wishlistPerDayNote(String amount, int days) {
    return 'Jika dibeli hari ini, sisa anggaran untuk $days hari berikutnya sekitar $amount per hari.';
  }

  @override
  String get wishlistRecordPurchase => 'Catat pembelian';

  @override
  String get wishlistLater => 'Tunda';

  @override
  String get wishlistChooseWallet => 'Bayar dari';

  @override
  String get wishlistPurchasedToast => 'Pembelian dicatat';

  @override
  String get wishlistSimulateHint =>
      'Lihat dampak pembelian ini ke anggaranmu.';

  @override
  String get focusTitle => 'Fokus';

  @override
  String get focusReadyTitle => 'Siap fokus';

  @override
  String get focusSelectActivity => 'Kegiatan apa yang sedang dikerjakan?';

  @override
  String get focusActivityHint => 'Contoh: Presentasi konsep';

  @override
  String get focusActivityRequired => 'Isi kegiatan terlebih dahulu.';

  @override
  String get focusStart => 'Mulai';

  @override
  String get focusPause => 'Jeda';

  @override
  String get focusResume => 'Lanjutkan';

  @override
  String get focusFinish => 'Selesaikan';

  @override
  String get focusFinishEarlyTitle => 'Akhiri sesi lebih awal?';

  @override
  String get focusFinishEarlyBody =>
      'Waktu fokus yang sudah berjalan tetap akan disimpan.';

  @override
  String get focusFinishEarlyConfirm => 'Akhiri sesi';

  @override
  String get focusKeepGoing => 'Lanjut fokus';

  @override
  String get focusBreakTitle => 'Istirahat sejenak';

  @override
  String get focusBreakBody =>
      'Lima menit untuk menyegarkan pikiran sebelum sesi berikutnya.';

  @override
  String get focusSkipBreak => 'Lewati istirahat';

  @override
  String get focusNextSession => 'Sesi berikutnya';

  @override
  String get focusSessionClearedTitle => 'Sesi selesai';

  @override
  String focusSessionClearedBody(int minutes) {
    return 'Kerja bagus. Kamu fokus selama $minutes menit.';
  }

  @override
  String get focusHistoryTitle => 'Riwayat fokus';

  @override
  String get focusStatsTitle => 'Statistik fokus';

  @override
  String get focusToday => 'Hari ini';

  @override
  String get focusYesterday => 'Kemarin';

  @override
  String get focusOlder => 'Sebelumnya';

  @override
  String focusMinutesCount(int minutes) {
    return '$minutes menit';
  }

  @override
  String focusSessionMeta(String time, int minutes) {
    return '$time • $minutes menit';
  }

  @override
  String get focusSevenDayMinutes => 'Menit dalam 7 hari';

  @override
  String focusSevenDayValue(int minutes) {
    return '$minutes menit';
  }

  @override
  String focusSessionsDone(int count) {
    return '$count sesi selesai';
  }

  @override
  String get focusAverageLabel => 'Rata-rata';

  @override
  String focusAverageValue(int minutes) {
    return '$minutes menit per sesi';
  }

  @override
  String get focusHistoryAction => 'Riwayat';

  @override
  String get focusStatsAction => 'Statistik';

  @override
  String get focusStartAction => 'Mulai fokus';

  @override
  String get focusNoHistory => 'Belum ada sesi fokus.';

  @override
  String focusSessionOf(int current, String total) {
    return 'Sesi $current dari $total';
  }

  @override
  String get focusEndedEarly => 'Diakhiri lebih awal';

  @override
  String get focusCompleted => 'Selesai';

  @override
  String get focusReadyHint => 'Pilih durasi dan mulai saat kamu siap.';

  @override
  String get focusChooseDuration => 'Durasi';

  @override
  String get focusInterrupted => 'Sesi diakhiri lebih awal';

  @override
  String get focusBack => 'Kembali';

  @override
  String get focusHistoryEmptyTitle => 'Belum ada sesi';

  @override
  String get focusHistoryEmptyBody =>
      'Mulai sesi fokus dan riwayatnya akan muncul di sini.';

  @override
  String get focusStatTotal => 'Total sesi';

  @override
  String get focusStatMinutes => 'Total menit';

  @override
  String get focusStatDays => 'Hari aktif';

  @override
  String get seed_bill_rent => 'Sewa kamar';

  @override
  String get seed_bill_internet => 'Internet rumah';

  @override
  String get seed_bill_electricity => 'Listrik';

  @override
  String get seed_wishlist_shoes => 'Sepatu lari';

  @override
  String get seed_wishlist_headphones => 'Headphone';

  @override
  String get seed_focus_presentation => 'Presentasi konsep';

  @override
  String get seed_focus_mikrotik => 'Belajar MikroTik';

  @override
  String get seed_focus_design => 'Revisi desain';

  @override
  String get seed_focus_writing => 'Latihan menulis';

  @override
  String get seed_focus_reading => 'Membaca';

  @override
  String get seed_focus_research => 'Riset';

  @override
  String get budgetWarningBadge => '80% terpakai';

  @override
  String get budgetReachedBadge => 'Batas tercapai';

  @override
  String get budgetOverBadge => 'Melebihi batas';

  @override
  String get budgetNoCategories =>
      'Belum ada batas kategori. Edit anggaran untuk membagi total.';

  @override
  String focusSavedMinutes(int minutes) {
    return '$minutes menit fokus tersimpan.';
  }

  @override
  String get focusSeeStats => 'Lihat statistik';

  @override
  String get focusRecentActivities => 'Kegiatan terakhir';

  @override
  String billsPaidOn(String date) {
    return 'Dibayar $date';
  }

  @override
  String get billsNoWalletOption => 'Tunai / pilih nanti';

  @override
  String get focusNoActivity => 'Tanpa kegiatan';

  @override
  String get wishlistSimulateAction => 'Simulasi';

  @override
  String get focusRunningTitle => 'Sesi fokus';

  @override
  String get focusPausedTitle => 'Dijeda';

  @override
  String get focusBreakHeader => 'Istirahat';

  @override
  String get focusInterruptedTitle => 'Sesi terhenti';

  @override
  String get profileEdit => 'Edit profil';

  @override
  String get profilePhoto => 'Foto profil';

  @override
  String get profilePhotoHint =>
      'Pilih avatar preset atau ambil foto dari galeri. Foto tetap di perangkat ini.';

  @override
  String get profilePhotoGallery => 'Pilih dari galeri';

  @override
  String get profilePhotoPresets => 'Avatar preset';

  @override
  String get profilePhotoRemove => 'Hapus foto';

  @override
  String get profilePhotoPickFailed => 'Gagal membuka galeri. Coba lagi.';

  @override
  String profilePresetLabel(int number) {
    return 'Avatar preset $number';
  }

  @override
  String get profileName => 'Nama tampilan';

  @override
  String get profileNameHint => 'Nama sapaan Ori';

  @override
  String get profileNameSave => 'Simpan nama';

  @override
  String get profileNameSaved => 'Nama diperbarui.';

  @override
  String get profileDemo => 'Profil contoh';

  @override
  String get profileLocal => 'Profil lokal';

  @override
  String get profileNone => 'Belum ada profil';

  @override
  String get profileLocalNote => 'Akun lokal. Data tetap di perangkat ini.';

  @override
  String get sectionInfo => 'Kurs & libur';

  @override
  String get homeWidgetsManage => 'Atur widget';

  @override
  String get homeWidgetsVisibility =>
      'Tampilkan atau sembunyikan widget beranda';

  @override
  String get homeWidgetHide => 'Sembunyikan widget';

  @override
  String get homeWidgetShow => 'Tampilkan widget';

  @override
  String get homeWidgetsAllHidden => 'Semua widget beranda disembunyikan.';

  @override
  String get infoTitle => 'Kurs & libur';

  @override
  String get infoRatesTitle => 'Kurs valas';

  @override
  String get infoNextHoliday => 'Libur berikutnya';

  @override
  String get infoEmpty => 'Muat kurs gratis dan hari libur nasional Indonesia.';

  @override
  String get infoLoad => 'Muat data';

  @override
  String get infoRefresh => 'Muat ulang';

  @override
  String get infoLoading => 'Memuat…';

  @override
  String get infoError => 'Gagal memuat data. Periksa koneksi.';

  @override
  String infoUpdated(String time) {
    return 'Diperbarui $time';
  }

  @override
  String infoRate(String code, String amount) {
    return '1 $code = $amount';
  }

  @override
  String infoHolidayOn(String date, String name) {
    return '$date · $name';
  }

  @override
  String get infoNoHoliday => 'Belum ada libur berikutnya.';

  @override
  String get infoNoRates => 'Kurs belum tersedia.';

  @override
  String get oriSettings => 'Pengaturan AI Ori';

  @override
  String get oriAiMode => 'Mode AI';

  @override
  String get oriAiLocal => 'Lokal saja · tanpa jaringan';

  @override
  String get oriAiGroq => 'Groq (API key gratis)';

  @override
  String get oriAiGemini => 'Google Gemini (API key gratis)';

  @override
  String get oriAiOpenRouter => 'OpenRouter (model gratis)';

  @override
  String get oriAiApiKey => 'API key';

  @override
  String get oriAiApiKeyHint => 'Hanya disimpan di perangkat ini';

  @override
  String get oriAiModel => 'Model';

  @override
  String get oriAiModelHint => 'Kosongkan untuk bawaan';

  @override
  String get oriAiSave => 'Simpan pengaturan AI';

  @override
  String get oriAiNote =>
      'AI cloud mengirim pertanyaan dan ringkasan ledger minimal ke provider pilihanmu. Mode privasi menyamarkan nominal. Key tetap di perangkat ini kecuali saat memanggil provider tersebut.';

  @override
  String oriCloudMode(String provider) {
    return 'AI cloud · $provider';
  }

  @override
  String get oriThinking => 'Ori sedang berpikir…';

  @override
  String get oriCloudError =>
      'AI cloud tidak bisa dihubungi — menampilkan jawaban lokal.';

  @override
  String get oriCloudMissingKey =>
      'Tambah API key gratis di pengaturan Ori untuk memakai AI cloud.';
}
