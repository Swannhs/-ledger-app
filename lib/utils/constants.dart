/// App-wide Bengali string constants.
/// Single source of truth — change language here only.
class Strings {
  Strings._();

  // App
  static const appName = 'হিসাবের খাতা';

  // Bottom nav
  static const navHome = 'হোম';
  static const navCustomers = 'গ্রাহক';
  static const navSuppliers = 'সাপ্লায়ার';
  static const navReports = 'রিপোর্ট';
  static const navSettings = 'সেটিংস';

  // Dashboard
  static const totalReceivable = 'মোট পাবো';
  static const totalPayable = 'মোট দেবো';
  static const netBalance = 'নিট ব্যালেন্স';
  static const recentTransactions = 'সাম্প্রতিক লেনদেন';
  static const noTransactionsYet = 'এখনো কোনো লেনদেন নেই';
  static const viewAll = 'সব দেখুন';

  // Customer
  static const customers = 'গ্রাহকসমূহ';
  static const addCustomer = 'গ্রাহক যোগ করুন';
  static const customerName = 'গ্রাহকের নাম';
  static const phoneNumber = 'ফোন নম্বর';
  static const noCustomers = 'কোনো গ্রাহক নেই';
  static const addFirstCustomer = 'প্রথম গ্রাহক যোগ করুন';
  static const searchCustomers = 'গ্রাহক খুঁজুন...';
  static const deleteCustomer = 'গ্রাহক মুছুন';
  static const editCustomer = 'গ্রাহক সম্পাদনা';
  static const deleteCustomerConfirm =
      'এই গ্রাহক এবং তার সব লেনদেন মুছে ফেলা হবে। আপনি কি নিশ্চিত?';
  static const settleUp = 'শোধ করুন';
  static const settleUpConfirm = 'এই গ্রাহকের বাকি শূন্য করা হবে। চালিয়ে যাবেন?';
  static const call = 'কল';
  static const sms = 'মেসেজ';

  // Supplier
  static const suppliers = 'সাপ্লায়ারসমূহ';
  static const addSupplier = 'সাপ্লায়ার যোগ করুন';
  static const supplierName = 'সাপ্লায়ারের নাম';
  static const noSuppliers = 'কোনো সাপ্লায়ার নেই';
  static const addFirstSupplier = 'প্রথম সাপ্লায়ার যোগ করুন';
  static const searchSuppliers = 'সাপ্লায়ার খুঁজুন...';
  static const deleteSupplier = 'সাপ্লায়ার মুছুন';
  static const editSupplier = 'সাপ্লায়ার সম্পাদনা';
  static const deleteSupplierConfirm =
      'এই সাপ্লায়ার এবং তার সব লেনদেন মুছে ফেলা হবে। আপনি কি নিশ্চিত?';

  // Transactions
  static const givenLabel = 'দিলাম';  // We gave → customer owes
  static const receivedLabel = 'পেলাম'; // We received
  static const addTransaction = 'লেনদেন যোগ করুন';
  static const amount = 'পরিমাণ (টাকা)';
  static const note = 'নোট (ঐচ্ছিক)';
  static const date = 'তারিখ';
  static const save = 'সংরক্ষণ করুন';
  static const cancel = 'বাতিল';
  static const deleteTransaction = 'লেনদেন মুছুন';
  static const deleteTransactionConfirm = 'এই লেনদেনটি মুছে ফেলবেন?';
  static const noTransactions = 'কোনো লেনদেন নেই';
  static const allTransactions = 'সব';
  static const onlyGiven = 'শুধু দিলাম';
  static const onlyReceived = 'শুধু পেলাম';
  static const transactionSummary = 'লেনদেন সারাংশ';
  static const shareReminder = 'রিমাইন্ডার শেয়ার করুন';
  static const copyMessage = 'বার্তা কপি করুন';
  static const shareNow = 'এখন শেয়ার করুন';
  static const copied = 'কপি হয়েছে';

  // Ledger / Detail
  static const ledger = 'হিসাব';
  static const balance = 'ব্যালেন্স';
  static const owesYou = 'পাবেন'; // customer owes you
  static const youOwe = 'দেবেন';  // you owe customer

  // Reports
  static const reports = 'রিপোর্ট';
  static const totalGiven = 'মোট দিলাম';
  static const totalReceived = 'মোট পেলাম';
  static const thisMonth = 'এই মাস';
  static const today = 'আজ';
  static const last7Days = 'গত ৭ দিন';
  static const last30Days = 'গত ৩০ দিন';
  static const allTime = 'সর্বকালীন';

  // Settings / Sync
  static const settings = 'সেটিংস';
  static const language = 'ভাষা';
  static const about = 'অ্যাপ সম্পর্কে';
  static const support = 'সাপোর্ট';
  static const syncStatus = 'সিঙ্ক স্ট্যাটাস';
  static const backupStatus = 'ব্যাকআপ অবস্থা';
  static const account = 'অ্যাকাউন্ট';
  static const syncComingSoon = 'ক্লাউড সিঙ্ক শীঘ্রই আসছে';
  static const localDataOnly = 'এখন ডেটা শুধু এই ডিভাইসেই সংরক্ষিত';
  static const bangla = 'বাংলা';
  static const english = 'English';

  // Filters/Sort
  static const filterAll = 'সব';
  static const filterReceivable = 'পাবো';
  static const filterPayable = 'দেবো';
  static const filterSettled = 'শোধ';
  static const sortNewest = 'নতুন';
  static const sortByName = 'নাম';
  static const sortByDue = 'বাকি বেশি';

  // Validation
  static const fieldRequired = 'এটি আবশ্যক';
  static const enterValidAmount = 'সঠিক পরিমাণ লিখুন';
  static const enterValidName = 'নাম লিখুন';

  // Actions
  static const confirm = 'নিশ্চিত করুন';
  static const delete = 'মুছুন';
}
