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
  String agendaProgressCount(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get agendaStart => 'Mulai';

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
  String get financeBucket1 => '1–7';

  @override
  String get financeBucket2 => '8–14';

  @override
  String get financeBucket3 => '15–21';

  @override
  String get financeBucket4 => '22–akhir';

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
  String get oriGreeting => 'Halo, aku Ori.';

  @override
  String get oriBody =>
      'Aku bantu kamu memahami uang dan waktu. Tanya apa saja, atau pilih salah satu ide di bawah.';

  @override
  String get oriLocalMode => 'Mode lokal · AI cloud nonaktif';

  @override
  String get oriPhaseNote =>
      'Percakapan AI cloud tersambung pada tahap berikutnya. Wawasan di bawah dihitung langsung dari data di perangkatmu.';

  @override
  String get oriSuggestionBudget => 'Berapa sisa anggaran hari ini?';

  @override
  String get oriSuggestionSpending => 'Ke mana uangku pergi bulan ini?';

  @override
  String get oriSuggestionAgenda => 'Apa agenda berikutnya?';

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
    return 'Agenda berikutnya: $time — $title.';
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
}
