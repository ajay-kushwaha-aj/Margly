export type JobStatus =
  | "searching"
  | "accepted"
  | "in_progress"
  | "quote_submitted"
  | "completed"
  | "cancelled";

export interface AdminJob {
  id: string;
  jobCode: string;
  trackingToken: string;
  truckNo: string;
  truckType: string;
  issue: string;
  highway: string;
  landmark: string;
  direction: string;
  driverName: string;
  driverPhone: string;
  mechanicId: string | null;
  mechanicName: string | null;
  priority: "standard" | "emergency";
  status: JobStatus;
  waitingMinutes: number;
  hasVoiceNote: boolean;
  photosCount: number;
  partsAmount: number;
  labourAmount: number;
  inspectionFee: number;
  emergencyFee: number;
  commission: number;
  totalBill: number;
  paymentMethod: "upi" | "cash" | "fleet_invoice";
  paymentStatus: "pending" | "paid";
  mapX: number; // % coordinate for interactive corridor map
  mapY: number;
  createdAt: string;
  timeline: Array<{ label: string; time: string; done: boolean }>;
}

export interface AdminMechanic {
  id: string;
  name: string;
  shopName: string;
  phone: string;
  corridor: string;
  status: "online" | "offline" | "busy" | "suspended";
  kycStatus: "verified" | "pending" | "rejected";
  tier: "free" | "pro";
  baseFee: number;
  rating: number;
  totalJobs: number;
  acceptanceRate: number;
  cancellationRate: number;
  totalEarnings: number;
  cashCommissionDue: number;
  specializations: string[];
  mapX: number;
  mapY: number;
  aadhaarRef: string;
}

export interface AdminDriver {
  id: string;
  name: string;
  phone: string;
  totalJobs: number;
  cancelCount: number;
  rating: number;
  trustStatus: "active" | "flagged" | "blocked";
  lastCorridor: string;
  flaggedReason?: string;
  flaggedAt?: string;
}

export interface FleetAccount {
  id: string;
  companyName: string;
  ownerName: string;
  phone: string;
  gstin: string;
  activeTrucks: number;
  ratePerTruck: number;
  zeroEmergencySurge: boolean;
  planExpiry: string;
  openBreakdowns: number;
}

export interface DisputeRecord {
  id: string;
  jobCode: string;
  driverName: string;
  mechanicName: string;
  category: string;
  claimedAmount: number;
  status: "open" | "investigating" | "resolved";
  summary: string;
}

export interface PayoutRecord {
  id: string;
  jobCode: string;
  mechanicName: string;
  grossAmount: number;
  commissionDeducted: number;
  netPayout: number;
  mode: "upi" | "razorpay_route";
  status: "pending" | "settled";
  date: string;
}

export interface AuditLogEntry {
  id: string;
  actor: string;
  role: string;
  action: string;
  target: string;
  reason: string;
  timestamp: string;
}

export type KycReviewStatus = "pending" | "changes_requested" | "verified" | "rejected";

export interface KycDocumentItem {
  id: string;
  type: "aadhaar_front" | "aadhaar_back" | "dl_front" | "shop_proof" | "live_selfie" | "workshop_front";
  label: string;
  fileRef: string;
  uploadedAt: string;
  verified: boolean;
  issueNote?: string;
}

export interface KycSubmission {
  id: string;
  applicantName: string;
  role: "mechanic" | "driver";
  phone: string;
  corridor: string;
  shopOrVehicle: string;
  aadhaarMasked: string; // UIDAI compliant XXXX-XXXX-1234 only
  dlOrRegNumber: string;
  submittedAt: string;
  status: KycReviewStatus;
  reviewerNote?: string;
  documents: KycDocumentItem[];
}

export interface PanicSosAlert {
  id: string;
  jobCode: string;
  trackingToken: string;
  driverName: string;
  phone: string;
  truckNo: string;
  highway: string;
  landmark: string;
  waitingMinutes: number;
  status: "active" | "acknowledged" | "resolved";
  triggeredAt: string;
  note: string;
}

export interface GrievanceTicket {
  id: string;
  ticketCode: string;
  userName: string;
  userRole: "driver" | "mechanic" | "fleet_owner";
  phone: string;
  category: string;
  jobCode?: string;
  subject: string;
  status: "open" | "investigating" | "resolved";
  createdAt: string;
  messages: Array<{ sender: "user" | "support"; text: string; time: string }>;
}

export const INITIAL_KYC_SUBMISSIONS: KycSubmission[] = [
  {
    id: "kyc-1",
    applicantName: "Sandeep Saini",
    role: "mechanic",
    phone: "+91 98122 44011",
    corridor: "NH-48 Bhiwadi–Neemrana",
    shopOrVehicle: "Saini Heavy Diesel Works · KM 94",
    aadhaarMasked: "XXXX-XXXX-4821",
    dlOrRegNumber: "UDYAM-HR-04-0029182",
    submittedAt: "2026-12-28 09:15 IST",
    status: "pending",
    documents: [
      { id: "doc-1a", type: "aadhaar_front", label: "Aadhaar Front (Masked)", fileRef: "mechanic-kyc/kyc-1/aadhaar_front.jpg", uploadedAt: "09:12 IST", verified: true },
      { id: "doc-1b", type: "aadhaar_back", label: "Aadhaar Back (Address)", fileRef: "mechanic-kyc/kyc-1/aadhaar_back.jpg", uploadedAt: "09:12 IST", verified: false },
      { id: "doc-1c", type: "live_selfie", label: "Live Selfie", fileRef: "mechanic-kyc/kyc-1/selfie.jpg", uploadedAt: "09:13 IST", verified: true },
      { id: "doc-1d", type: "shop_proof", label: "PAN / Shop Proof", fileRef: "mechanic-kyc/kyc-1/shop_proof.jpg", uploadedAt: "09:14 IST", verified: false },
      { id: "doc-1e", type: "workshop_front", label: "Workshop Front Photo", fileRef: "mechanic-kyc/kyc-1/workshop_front.jpg", uploadedAt: "09:15 IST", verified: true },
    ],
  },
  {
    id: "kyc-2",
    applicantName: "Harish Patel",
    role: "mechanic",
    phone: "+91 97845 31029",
    corridor: "NH-48 Behror–Kotputli",
    shopOrVehicle: "Patel Highway Tyre & Air Brake",
    aadhaarMasked: "XXXX-XXXX-9034",
    dlOrRegNumber: "UDYAM-RJ-14-0088120",
    submittedAt: "2026-12-28 10:42 IST",
    status: "pending",
    documents: [
      { id: "doc-2a", type: "aadhaar_front", label: "Aadhaar Front (Masked)", fileRef: "mechanic-kyc/kyc-2/aadhaar_front.jpg", uploadedAt: "10:40 IST", verified: true },
      { id: "doc-2b", type: "aadhaar_back", label: "Aadhaar Back (Address)", fileRef: "mechanic-kyc/kyc-2/aadhaar_back.jpg", uploadedAt: "10:40 IST", verified: true },
      { id: "doc-2c", type: "live_selfie", label: "Live Selfie", fileRef: "mechanic-kyc/kyc-2/selfie.jpg", uploadedAt: "10:41 IST", verified: false },
      { id: "doc-2d", type: "shop_proof", label: "PAN / Shop Proof", fileRef: "mechanic-kyc/kyc-2/shop_proof.jpg", uploadedAt: "10:41 IST", verified: true },
      { id: "doc-2e", type: "workshop_front", label: "Workshop Front Photo", fileRef: "mechanic-kyc/kyc-2/workshop_front.jpg", uploadedAt: "10:42 IST", verified: true },
    ],
  },
  {
    id: "kyc-3",
    applicantName: "Pawan Tiwari",
    role: "driver",
    phone: "+91 94511 77820",
    corridor: "NH-48 Manesar–Dharuhera",
    shopOrVehicle: "HR55CD7721 · 12-Wheeler",
    aadhaarMasked: "XXXX-XXXX-6612",
    dlOrRegNumber: "HR-26-2021-0094811",
    submittedAt: "2026-12-27 18:20 IST",
    status: "changes_requested",
    reviewerNote: "Aadhaar back image is blurry — requested clear daytime re-upload.",
    documents: [
      { id: "doc-3a", type: "dl_front", label: "Driving Licence (Front)", fileRef: "driver-kyc/kyc-3/dl_front.jpg", uploadedAt: "18:18 IST", verified: true },
      { id: "doc-3b", type: "live_selfie", label: "Live Selfie", fileRef: "driver-kyc/kyc-3/selfie.jpg", uploadedAt: "18:18 IST", verified: true },
      { id: "doc-3c", type: "aadhaar_front", label: "Aadhaar Front (Masked)", fileRef: "driver-kyc/kyc-3/aadhaar_front.jpg", uploadedAt: "18:19 IST", verified: true },
      { id: "doc-3d", type: "aadhaar_back", label: "Aadhaar Back (Address)", fileRef: "driver-kyc/kyc-3/aadhaar_back.jpg", uploadedAt: "18:20 IST", verified: false, issueNote: "Address text blurry / glare" },
    ],
  },
  {
    id: "kyc-4",
    applicantName: "Rajesh Sharma",
    role: "mechanic",
    phone: "+91 75100 66167",
    corridor: "NH-48 Gurugram–Jaipur",
    shopOrVehicle: "Sharma Express Highway Garage",
    aadhaarMasked: "XXXX-XXXX-1234",
    dlOrRegNumber: "UDYAM-HR-26-0041900",
    submittedAt: "2026-12-24 14:05 IST",
    status: "verified",
    documents: [
      { id: "doc-4a", type: "aadhaar_front", label: "Aadhaar Front (Masked)", fileRef: "mechanic-kyc/kyc-4/aadhaar_front.jpg", uploadedAt: "14:00 IST", verified: true },
      { id: "doc-4b", type: "aadhaar_back", label: "Aadhaar Back (Address)", fileRef: "mechanic-kyc/kyc-4/aadhaar_back.jpg", uploadedAt: "14:01 IST", verified: true },
      { id: "doc-4c", type: "live_selfie", label: "Live Selfie", fileRef: "mechanic-kyc/kyc-4/selfie.jpg", uploadedAt: "14:02 IST", verified: true },
      { id: "doc-4d", type: "shop_proof", label: "PAN / Shop Proof", fileRef: "mechanic-kyc/kyc-4/shop_proof.jpg", uploadedAt: "14:03 IST", verified: true },
      { id: "doc-4e", type: "workshop_front", label: "Workshop Front Photo", fileRef: "mechanic-kyc/kyc-4/workshop_front.jpg", uploadedAt: "14:05 IST", verified: true },
    ],
  },
];

export const INITIAL_PANIC_ALERTS: PanicSosAlert[] = [
  {
    id: "pan-1",
    jobCode: "MRG-7B19E4",
    trackingToken: "track-7b19e4",
    driverName: "Ramesh Yadav",
    phone: "+91 98765 43210",
    truckNo: "RJ14GC8890",
    highway: "NH-48",
    landmark: "KM 122 Near Behror Flyover (Jaipur side)",
    waitingMinutes: 6,
    status: "active",
    triggeredAt: "2026-12-28 13:31 IST",
    note: "Driver pressed Panic SOS — unlit highway shoulder, low battery.",
  },
];

export const INITIAL_GRIEVANCES: GrievanceTicket[] = [
  {
    id: "grv-1",
    ticketCode: "GRV-2026-84K9M2",
    userName: "Rakesh Meena",
    userRole: "driver",
    phone: "+91 98290 11223",
    category: "Billing / Quote dispute",
    jobCode: "MRG-4D22K9",
    subject: "Extra ₹450 labour charged beyond approved quote",
    status: "open",
    createdAt: "2026-12-28 10:15 IST",
    messages: [
      { sender: "user", text: "Approved ₹1,400 quote on app but mechanic demanded ₹1,850 cash.", time: "10:15 IST" },
      { sender: "support", text: "Ticket received. Reviewing signed quote snapshot and payment ledger.", time: "10:28 IST" },
    ],
  },
  {
    id: "grv-2",
    ticketCode: "TKT-2026-39P4X1",
    userName: "Pawan Tiwari",
    userRole: "driver",
    phone: "+91 94511 77820",
    category: "KYC re-upload help",
    subject: "Unable to locate Aadhaar back re-upload option",
    status: "investigating",
    createdAt: "2026-12-27 19:02 IST",
    messages: [
      { sender: "user", text: "My KYC shows changes requested. Where do I upload new photo?", time: "19:02 IST" },
    ],
  },
  {
    id: "grv-3",
    ticketCode: "GRV-2026-11A7Z5",
    userName: "Bharat Cargo Logistics",
    userRole: "fleet_owner",
    phone: "+91 98111 40001",
    category: "GST Invoice",
    jobCode: "MRG-51D44N",
    subject: "Need corrected GSTIN on December consolidated PDF",
    status: "resolved",
    createdAt: "2026-12-25 14:40 IST",
    messages: [
      { sender: "user", text: "Please update GSTIN on fleet summary invoice.", time: "14:40 IST" },
      { sender: "support", text: "Updated and re-issued A4 GST PDF successfully.", time: "15:10 IST" },
    ],
  },
];

export interface PricingEngineState {
  commissionFreePct: number;
  commissionProPct: number;
  commissionPartsPct: number;
  baseInspectionFee: number;
  emergencySurgeFee: number;
  nightStartHour: number;
  nightEndHour: number;
  wave1Km: number;
  wave1Sec: number;
  wave2Km: number;
  wave2Sec: number;
  wave3Km: number;
  mechanicProMonthly: number;
  fleetTruckMonthly: number;
  cancelFlagThreshold: number;
  cancelFlagWindowHours: number;
}

export const INITIAL_PRICING: PricingEngineState = {
  commissionFreePct: 10,
  commissionProPct: 5,
  commissionPartsPct: 0,
  baseInspectionFee: 300,
  emergencySurgeFee: 299,
  nightStartHour: 22,
  nightEndHour: 6,
  wave1Km: 15,
  wave1Sec: 90,
  wave2Km: 35,
  wave2Sec: 90,
  wave3Km: 60,
  mechanicProMonthly: 399,
  fleetTruckMonthly: 199,
  cancelFlagThreshold: 3,
  cancelFlagWindowHours: 24,
};

export const HOURLY_DEMAND_DATA = [
  { hour: "00h", breakdowns: 4, mechanics: 18 },
  { hour: "04h", breakdowns: 7, mechanics: 14 },
  { hour: "08h", breakdowns: 6, mechanics: 28 },
  { hour: "12h", breakdowns: 9, mechanics: 38 },
  { hour: "16h", breakdowns: 11, mechanics: 42 },
  { hour: "20h", breakdowns: 14, mechanics: 36 },
  { hour: "23h", breakdowns: 8, mechanics: 22 },
];

export const REVENUE_SPLIT_DATA = [
  { name: "Booking commission", value: 42800, color: "#0a2463" },
  { name: "Emergency surge", value: 31400, color: "#ff5722" },
  { name: "Mechanic Pro plans", value: 23940, color: "#10b981" },
  { name: "Fleet monthly plans", value: 38606, color: "#475569" },
];

export const INITIAL_JOBS: AdminJob[] = [
  {
    id: "j1",
    jobCode: "MRG-9F42D1",
    trackingToken: "track-9f42d1",
    truckNo: "HR55CD7788",
    truckType: "12-Wheeler",
    issue: "Air Brake Leak",
    highway: "NH-48",
    landmark: "Behror Toll Plaza, KM 134",
    direction: "Jaipur to Delhi",
    driverName: "Suresh Gurjar",
    driverPhone: "+91 99887 76655",
    mechanicId: null,
    mechanicName: null,
    priority: "emergency",
    status: "searching",
    waitingMinutes: 5,
    hasVoiceNote: true,
    photosCount: 2,
    partsAmount: 0,
    labourAmount: 0,
    inspectionFee: 300,
    emergencyFee: 299,
    commission: 0,
    totalBill: 599,
    paymentMethod: "upi",
    paymentStatus: "pending",
    mapX: 34,
    mapY: 62,
    createdAt: "02:34 AM",
    timeline: [
      { label: "Created", time: "02:34 AM", done: true },
      { label: "Dispatched (Wave 2 — 35 km)", time: "02:36 AM", done: true },
      { label: "Accepted", time: "Pending", done: false },
      { label: "Start OTP verified", time: "Pending", done: false },
      { label: "Quote approved", time: "Pending", done: false },
      { label: "End OTP verified", time: "Pending", done: false },
      { label: "Paid", time: "Pending", done: false },
    ],
  },
  {
    id: "j2",
    jobCode: "MRG-7B19E4",
    trackingToken: "track-7b19e4",
    truckNo: "RJ14GC8890",
    truckType: "14-Wheeler",
    issue: "Tyre Burst",
    highway: "NH-48",
    landmark: "Neemrana Flyover, KM 122",
    direction: "Delhi to Jaipur",
    driverName: "Ramesh Yadav",
    driverPhone: "+91 98765 43210",
    mechanicId: "m1",
    mechanicName: "Rajesh Sharma",
    priority: "emergency",
    status: "accepted",
    waitingMinutes: 1,
    hasVoiceNote: true,
    photosCount: 1,
    partsAmount: 0,
    labourAmount: 0,
    inspectionFee: 300,
    emergencyFee: 0,
    commission: 15,
    totalBill: 300,
    paymentMethod: "fleet_invoice",
    paymentStatus: "pending",
    mapX: 52,
    mapY: 44,
    createdAt: "02:26 AM",
    timeline: [
      { label: "Created", time: "02:26 AM", done: true },
      { label: "Dispatched (Wave 1 — 15 km)", time: "02:26 AM", done: true },
      { label: "Accepted by Rajesh Sharma", time: "02:28 AM", done: true },
      { label: "Start OTP verified", time: "En route (ETA 14m)", done: false },
      { label: "Quote approved", time: "Pending", done: false },
      { label: "End OTP verified", time: "Pending", done: false },
      { label: "Paid", time: "Pending", done: false },
    ],
  },
  {
    id: "j3",
    jobCode: "MRG-6C08A2",
    trackingToken: "track-6c08a2",
    truckNo: "HR55AB1234",
    truckType: "10-Wheeler",
    issue: "Engine Overheat",
    highway: "NH-48",
    landmark: "Manesar IMT Cut, KM 46",
    direction: "Delhi to Jaipur",
    driverName: "Manoj Kumar",
    driverPhone: "+91 98100 45123",
    mechanicId: "m2",
    mechanicName: "Harish Patel",
    priority: "standard",
    status: "in_progress",
    waitingMinutes: 0,
    hasVoiceNote: false,
    photosCount: 3,
    partsAmount: 1450,
    labourAmount: 900,
    inspectionFee: 300,
    emergencyFee: 0,
    commission: 120,
    totalBill: 2650,
    paymentMethod: "upi",
    paymentStatus: "pending",
    mapX: 72,
    mapY: 28,
    createdAt: "01:48 AM",
    timeline: [
      { label: "Created", time: "01:48 AM", done: true },
      { label: "Dispatched", time: "01:48 AM", done: true },
      { label: "Accepted by Harish Patel", time: "01:50 AM", done: true },
      { label: "Start OTP verified", time: "02:11 AM", done: true },
      { label: "Quote approved (₹2,650)", time: "02:19 AM", done: true },
      { label: "End OTP verified", time: "Repairing", done: false },
      { label: "Paid", time: "Pending", done: false },
    ],
  },
  {
    id: "j4",
    jobCode: "MRG-5A91F0",
    trackingToken: "track-5a91f0",
    truckNo: "UP16KT4412",
    truckType: "Trailer",
    issue: "Battery Dead",
    highway: "NH-48",
    landmark: "Dharuhera Chowk, KM 72",
    direction: "Jaipur to Delhi",
    driverName: "Dinesh Pal",
    driverPhone: "+91 97123 66789",
    mechanicId: "m1",
    mechanicName: "Rajesh Sharma",
    priority: "standard",
    status: "completed",
    waitingMinutes: 0,
    hasVoiceNote: false,
    photosCount: 1,
    partsAmount: 0,
    labourAmount: 650,
    inspectionFee: 300,
    emergencyFee: 0,
    commission: 48,
    totalBill: 950,
    paymentMethod: "upi",
    paymentStatus: "paid",
    mapX: 60,
    mapY: 34,
    createdAt: "11:15 PM",
    timeline: [
      { label: "Created", time: "11:15 PM", done: true },
      { label: "Dispatched", time: "11:15 PM", done: true },
      { label: "Accepted", time: "11:17 PM", done: true },
      { label: "Start OTP verified", time: "11:32 PM", done: true },
      { label: "Quote approved", time: "11:36 PM", done: true },
      { label: "End OTP verified", time: "12:04 AM", done: true },
      { label: "Paid via UPI", time: "12:06 AM", done: true },
    ],
  },
];

export const INITIAL_MECHANICS: AdminMechanic[] = [
  {
    id: "m1",
    name: "Rajesh Sharma",
    shopName: "Sharma Highway Truck Care",
    phone: "+91 98112 23344",
    corridor: "NH-48 Neemrana",
    status: "busy",
    kycStatus: "verified",
    tier: "pro",
    baseFee: 300,
    rating: 4.8,
    totalJobs: 142,
    acceptanceRate: 94,
    cancellationRate: 2.1,
    totalEarnings: 184200,
    cashCommissionDue: 240,
    specializations: ["Air Brake", "Engine", "Tyre"],
    mapX: 48,
    mapY: 46,
    aadhaarRef: "XXXX-XXXX-4821",
  },
  {
    id: "m2",
    name: "Harish Patel",
    shopName: "Patel Diesel & Axle Works",
    phone: "+91 98115 77821",
    corridor: "NH-48 Manesar",
    status: "online",
    kycStatus: "verified",
    tier: "free",
    baseFee: 300,
    rating: 4.6,
    totalJobs: 68,
    acceptanceRate: 88,
    cancellationRate: 4.4,
    totalEarnings: 89400,
    cashCommissionDue: 680,
    specializations: ["Engine", "Clutch", "Battery"],
    mapX: 74,
    mapY: 31,
    aadhaarRef: "XXXX-XXXX-9104",
  },
  {
    id: "m3",
    name: "Imran Khan",
    shopName: "Express NH48 Tyre & Brake",
    phone: "+91 97110 88234",
    corridor: "NH-48 Shahjahanpur",
    status: "online",
    kycStatus: "verified",
    tier: "pro",
    baseFee: 300,
    rating: 4.9,
    totalJobs: 96,
    acceptanceRate: 96,
    cancellationRate: 1.0,
    totalEarnings: 126500,
    cashCommissionDue: 120,
    specializations: ["Tyre", "Air Brake", "Towing"],
    mapX: 28,
    mapY: 69,
    aadhaarRef: "XXXX-XXXX-7723",
  },
  {
    id: "m4",
    name: "Mahendra Singh",
    shopName: "Singh Heavy Truck Workshop",
    phone: "+91 99104 55319",
    corridor: "NH-48 Kotputli",
    status: "offline",
    kycStatus: "pending",
    tier: "free",
    baseFee: 300,
    rating: 0,
    totalJobs: 0,
    acceptanceRate: 0,
    cancellationRate: 0,
    totalEarnings: 0,
    cashCommissionDue: 0,
    specializations: ["Engine", "Electrical"],
    mapX: 21,
    mapY: 76,
    aadhaarRef: "XXXX-XXXX-3318",
  },
  {
    id: "m5",
    name: "Vikash Jat",
    shopName: "Jat Auto & Welding Point",
    phone: "+91 96501 22419",
    corridor: "NH-48 Bawal",
    status: "offline",
    kycStatus: "pending",
    tier: "free",
    baseFee: 350,
    rating: 0,
    totalJobs: 0,
    acceptanceRate: 0,
    cancellationRate: 0,
    totalEarnings: 0,
    cashCommissionDue: 0,
    specializations: ["Air Brake", "Towing"],
    mapX: 43,
    mapY: 54,
    aadhaarRef: "XXXX-XXXX-6602",
  },
];

export const INITIAL_DRIVERS: AdminDriver[] = [
  { id: "d1", name: "Ramesh Yadav", phone: "+91 98765 43210", totalJobs: 9, cancelCount: 0, rating: 4.9, trustStatus: "active", lastCorridor: "NH-48 Neemrana" },
  { id: "d2", name: "Suresh Gurjar", phone: "+91 99887 76655", totalJobs: 4, cancelCount: 1, rating: 4.6, trustStatus: "active", lastCorridor: "NH-48 Behror" },
  { id: "d3", name: "Kailash Verma", phone: "+91 93122 00192", totalJobs: 5, cancelCount: 4, rating: 3.1, trustStatus: "flagged", lastCorridor: "NH-48 Manesar", flaggedReason: "4 cancellations in 24h (threshold: 3)", flaggedAt: "2026-12-28 11:40 IST" },
  { id: "d4", name: "Mahesh Chauhan", phone: "+91 98114 22019", totalJobs: 6, cancelCount: 2, rating: 4.2, trustStatus: "active", lastCorridor: "NH-48 Dharuhera" },
];

export const INITIAL_FLEETS: FleetAccount[] = [
  { id: "f1", companyName: "Bharat Cargo Logistics", ownerName: "Ajay Agarwal", phone: "+91 98111 40001", gstin: "07AABCB1234K1Z5", activeTrucks: 64, ratePerTruck: 199, zeroEmergencySurge: true, planExpiry: "2027-03-31", openBreakdowns: 1 },
  { id: "f2", companyName: "Aravalli Roadways Pvt Ltd", ownerName: "Sanjeev Choudhary", phone: "+91 98290 77881", gstin: "08AAECA4567M1Z2", activeTrucks: 42, ratePerTruck: 199, zeroEmergencySurge: true, planExpiry: "2027-01-20", openBreakdowns: 0 },
  { id: "f3", companyName: "Northline Freight Corp", ownerName: "Deepak Malhotra", phone: "+91 98104 66210", gstin: "06AABCN9012P1Z8", activeTrucks: 88, ratePerTruck: 199, zeroEmergencySurge: true, planExpiry: "2027-06-15", openBreakdowns: 1 },
];

export const INITIAL_DISPUTES: DisputeRecord[] = [
  {
    id: "dp1",
    jobCode: "MRG-4D22K9",
    driverName: "Rakesh Meena",
    mechanicName: "Harish Patel",
    category: "Overcharging",
    claimedAmount: 450,
    status: "open",
    summary: "Driver reports clutch cable quoted ₹1,450 vs local bill ₹1,000.",
  },
];

export const INITIAL_PAYOUTS: PayoutRecord[] = [
  { id: "po1", jobCode: "MRG-5A91F0", mechanicName: "Rajesh Sharma", grossAmount: 950, commissionDeducted: 48, netPayout: 902, mode: "upi", status: "pending", date: "2026-12-27" },
  { id: "po2", jobCode: "MRG-3E14B7", mechanicName: "Imran Khan", grossAmount: 2400, commissionDeducted: 95, netPayout: 2305, mode: "razorpay_route", status: "settled", date: "2026-12-26" },
  { id: "po3", jobCode: "MRG-2C88L1", mechanicName: "Harish Patel", grossAmount: 1850, commissionDeducted: 185, netPayout: 1665, mode: "upi", status: "pending", date: "2026-12-26" },
];

export const INITIAL_AUDIT_LOGS: AuditLogEntry[] = [
  { id: "al1", actor: "Vikram Rathore", role: "super_admin", action: "review_kyc", target: "Imran Khan (m3)", reason: "Aadhaar and workshop photo verified", timestamp: "2026-12-26 18:40 IST" },
  { id: "al2", actor: "Neha Sharma", role: "finance_manager", action: "settle_payout", target: "PO-2 (₹2,305)", reason: "Razorpay Route payout completed", timestamp: "2026-12-26 16:15 IST" },
];

export function formatINR(amount: number): string {
  return `₹${amount.toLocaleString("en-IN")}`;
}
