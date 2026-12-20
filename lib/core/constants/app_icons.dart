import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Icon choices used across the app, so each concept has one icon.
abstract final class AppIcons {
  static const IconData dashboard = LucideIcons.house;
  static const IconData dashboardFilled = LucideIcons.house;
  static const IconData more = LucideIcons.layoutGrid;
  static const IconData moreFilled = LucideIcons.layoutGrid;
  static const IconData menu = LucideIcons.menu;
  static const IconData pageSize = LucideIcons.fileText;
  static const IconData stamp = LucideIcons.stamp;
  static const IconData support = LucideIcons.headset;
  static const IconData invoiceFilled = LucideIcons.receiptText;
  static const IconData clientFilled = LucideIcons.users;
  static const IconData addRounded = LucideIcons.plus;
  static const IconData invoice = LucideIcons.receiptText;
  static const IconData quote = LucideIcons.calculator;
  static const IconData quoteFilled = LucideIcons.calculator;
  static const IconData receipt = LucideIcons.receipt;
  static const IconData client = LucideIcons.user;
  static const IconData clientAdd = LucideIcons.userPlus;
  static const IconData clients = LucideIcons.users;
  static const IconData expandMore = LucideIcons.chevronsDown;
  static const IconData expandLess = LucideIcons.chevronsUp;
  static const IconData item = LucideIcons.package;
  static const IconData payment = LucideIcons.banknote;
  static const IconData settings = LucideIcons.settings;
  static const IconData add = LucideIcons.plus;
  static const IconData edit = LucideIcons.pencil;
  static const IconData oneOff = LucideIcons.penLine;
  static const IconData delete = LucideIcons.trash2;
  static const IconData share = LucideIcons.share2;
  static const IconData print = LucideIcons.printer;
  static const IconData search = LucideIcons.search;
  static const IconData filter = LucideIcons.listFilter;
  static const IconData language = LucideIcons.languages;
  static const IconData themeLight = LucideIcons.sun;
  static const IconData themeDark = LucideIcons.moon;
  static const IconData themeSystem = LucideIcons.sunMoon;
  static const IconData date = LucideIcons.calendar;
  static const IconData dropdown = LucideIcons.chevronDown;
  static const IconData chevronRight = LucideIcons.chevronRight;
  static const IconData close = LucideIcons.x;
  static const IconData retry = LucideIcons.rotateCw;
  static const IconData error = LucideIcons.circleAlert;
  static const IconData success = LucideIcons.circleCheck;
  static const IconData info = LucideIcons.info;
  static const IconData warning = LucideIcons.triangleAlert;
  static const IconData widgets = LucideIcons.layoutDashboard;
  static const IconData business = LucideIcons.store;
  static const IconData phone = LucideIcons.phone;
  static const IconData email = LucideIcons.mail;
  static const IconData website = LucideIcons.globe;
  static const IconData image = LucideIcons.imagePlus;
  static const IconData signature = LucideIcons.signature;
  static const IconData undo = LucideIcons.undo2;
  static const IconData eraser = LucideIcons.eraser;
  static const IconData shoppingList = LucideIcons.shoppingBasket;
  static const IconData minus = LucideIcons.minus;
  static const IconData moreVert = LucideIcons.ellipsisVertical;
  static const IconData back = LucideIcons.chevronLeft;
  static const IconData forward = LucideIcons.arrowRight;
  static const IconData check = LucideIcons.check;
  static const IconData palette = LucideIcons.palette;
  static const IconData logoColor = LucideIcons.sparkles;
  static const IconData pdf = LucideIcons.fileText;
  static const IconData download = LucideIcons.download;

  /// Pick a backup file from the phone to restore.
  static const IconData restoreFile = LucideIcons.folderOpen;
  static const IconData backup = LucideIcons.cloudUpload;
  static const IconData restore = LucideIcons.archiveRestore;
  static const IconData pro = LucideIcons.crown;
  static const IconData proBadge = LucideIcons.crown;
  static const IconData lock = LucideIcons.lock;
  static const IconData watchAd = LucideIcons.circlePlay;
  static const IconData privacy = LucideIcons.shield;
  static const IconData terms = LucideIcons.fileText;
  static const IconData template = LucideIcons.layoutTemplate;
  static const IconData adjust = LucideIcons.slidersHorizontal;
  static const IconData currency = LucideIcons.circleDollarSign;
  static const IconData tax = LucideIcons.percent;
  static const IconData taxInclusive = LucideIcons.receiptText;
  static const IconData numbering = LucideIcons.hash;
  static const IconData paymentMethod = LucideIcons.creditCard;
  static const IconData notes = LucideIcons.stickyNote;
  static const IconData preview = LucideIcons.eye;

  // Settings rows: Lucide line icons, drawn plain in the text color.
  static const IconData setLanguage = LucideIcons.languages;
  static const IconData setCurrency = LucideIcons.circleDollarSign;
  static const IconData setDueDate = LucideIcons.calendarClock;
  static const IconData setTax = LucideIcons.percent;
  static const IconData setTaxInclusive = LucideIcons.receiptText;
  static const IconData setNumbering = LucideIcons.hash;
  static const IconData setBackup = LucideIcons.cloudUpload;
  static const IconData setConsent = LucideIcons.shieldCheck;
  static const IconData setPrivacy = LucideIcons.shield;
  static const IconData setTerms = LucideIcons.fileText;
  static const IconData setDebug = LucideIcons.crown;

  // Support page (Lucide).
  static const IconData supportHero = LucideIcons.lifeBuoy;
  static const IconData mail = LucideIcons.mail;
  static const IconData copy = LucideIcons.copy;
  static const IconData faq = LucideIcons.messageCircleQuestion;
  static const IconData tip = LucideIcons.lightbulb;
  static const IconData tipCheck = LucideIcons.check;

  static const IconData chat = LucideIcons.messageCircle;
  static const IconData address = LucideIcons.mapPin;
  static const IconData star = LucideIcons.star;
  static const IconData unchecked = LucideIcons.circle;

  // Paywall and Pro welcome.
  static const IconData noAds = LucideIcons.megaphoneOff;
  static const IconData noFooter = LucideIcons.fileX;
  static const IconData unlimited = LucideIcons.infinity;
  static const IconData welcome = LucideIcons.partyPopper;
  static const IconData openExternal = LucideIcons.externalLink;

  // Invoice preview and Customize.
  static const IconData send = LucideIcons.send;

  /// Share a document as a picture (chat apps show it inline).
  static const IconData shareImage = LucideIcons.image;
  static const IconData fontSize = LucideIcons.aLargeSmall;
  static const IconData options = LucideIcons.toggleRight;
  static const IconData logo = LucideIcons.image;
  static const IconData reset = LucideIcons.rotateCcw;
}
