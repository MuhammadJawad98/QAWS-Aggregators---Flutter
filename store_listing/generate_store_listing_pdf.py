#!/usr/bin/env python3
"""Generate a copy-paste store listing PDF for QAWS Aggregators."""

from pathlib import Path
from typing import Optional

from fpdf import FPDF

FONT = "/System/Library/Fonts/Supplemental/Arial Unicode.ttf"
BOLD = "/System/Library/Fonts/Supplemental/Arial Bold.ttf"
OUT = Path(__file__).with_name("QAWS_Aggregators_Store_Listing.pdf")

TEAL = (14, 71, 82)
ACCENT = (15, 118, 110)
INK = (16, 33, 31)
MUTED = (75, 95, 92)
LINE = (215, 226, 223)
BOX = (243, 246, 245)
WHITE = (255, 255, 255)

IOS_NAME = "QAWS Aggregators"
IOS_SUBTITLE = "View & complete orders"
IOS_PROMO = (
    "Create your staff account on the QAWS website, then sign in here to view "
    "your orders, look up any ticket by order ID, and mark orders complete."
)
IOS_KEYWORDS = (
    "order,receipt,cashier,POS,ticket,restaurant,reconciliation,lookup,"
    "staff,photo,upload,invoice,branch"
)
PLAY_NAME = "QAWS Aggregators"
PLAY_SHORT = "View your orders, look them up by ID, and mark them complete."

DESCRIPTION = """QAWS Aggregators is a staff app for restaurant and POS teams. Create your account on the QAWS website, then sign in here to see your orders, open full order details, look up any ticket by order ID, and mark orders complete.

GET STARTED
• Register your staff account on the QAWS website
• After your account is ready, sign in on this app with the same username and password
• Choose your open POS session to load the orders that need attention

WHAT YOU CAN DO
• View the orders assigned to your POS session
• Search and filter by source, display ID, or receipt
• Open order details including items, amount, date, status, and order ID
• Look up any order by typing its order ID, even if it is not on your current list
• Photograph or attach POS and delivery-platform tickets
• Mark an order complete after the required photos are submitted

When an order is marked complete, it leaves your pending list so you can focus on what still needs work.

WHO THIS APP IS FOR
This app is for authorized QAWS restaurant staff only. It is not a public food-ordering or delivery app. Customers cannot place orders here.

PRIVACY
Account details and ticket photos are used only to review and complete workplace orders. They are not used for advertising or tracking.

NEED HELP?
Register or reset access on the QAWS website, or ask your manager for staff login details."""

WHATS_NEW = (
    "First public release. Staff can sign in, view orders, look up any order "
    "by ID, attach ticket photos, and mark orders complete."
)

REVIEW_NOTES = """This is a staff / workplace app for QAWS restaurant cashiers and operations, not a consumer ordering app.

HOW ACCOUNTS WORK
Staff register on the company website. There is no public self-serve consumer signup inside the app. Please use the demo staff account below to review the full flow.

DEMO ACCOUNT (replace before submit)
Username: [ADD REVIEWER USERNAME]
Password: [ADD REVIEWER PASSWORD]
Website for registration (if needed): https://www.freshhouse.com.sa

REVIEW FLOW
1. Sign in with the demo account
2. Select a POS that has an open session (the picker only lists open sessions)
3. View the pending order list
4. Open any order to see details, including Order ID
5. Use Look up order, enter a valid numeric order ID, and fetch details
6. On a pending order, upload 3–6 ticket photos to mark it complete

PERMISSIONS
• Camera and Photo Library: only to photograph or attach order tickets for reconciliation. Not used for tracking or advertising.
• No microphone, location, tracking, or advertising SDKs.

ENCRYPTION
Standard HTTPS only. ITSAppUsesNonExemptEncryption is false / Play App Signing with TLS in transit. No custom encryption.

If a POS session is not open, the order list will be empty. Please use the demo POS that already has an open session."""


class Doc(FPDF):
    def header(self):
        if self.page_no() == 1:
            return
        self.set_fill_color(*TEAL)
        self.rect(0, 0, 210, 12, "F")
        self.set_font("Body", "", 8)
        self.set_text_color(*WHITE)
        self.set_xy(16, 3.5)
        self.cell(0, 5, "QAWS Aggregators  ·  App Store & Play Store listing copy", align="L")
        self.set_xy(-30, 3.5)
        self.cell(14, 5, f"{self.page_no()}", align="R")
        self.set_text_color(*INK)
        self.ln(10)

    def footer(self):
        if self.page_no() == 1:
            return
        self.set_y(-12)
        self.set_font("Body", "", 8)
        self.set_text_color(*MUTED)
        self.cell(
            0,
            6,
            "Copy each field into App Store Connect or Play Console. Do not edit character limits.",
            align="C",
        )


def _count(text: str) -> int:
    return len(text)


def add_fonts(pdf: Doc) -> None:
    pdf.add_font("Body", "", FONT)
    pdf.add_font("Body", "B", BOLD if Path(BOLD).exists() else FONT)


def cover(pdf: Doc) -> None:
    pdf.add_page()
    pdf.set_fill_color(*TEAL)
    pdf.rect(0, 0, 210, 297, "F")
    pdf.set_fill_color(*ACCENT)
    pdf.rect(0, 214, 210, 83, "F")
    pdf.set_text_color(*WHITE)
    pdf.set_font("Body", "", 11)
    pdf.set_xy(20, 36)
    pdf.cell(0, 8, "STORE LISTING PACK  ·  v1.0.0")
    pdf.set_font("Body", "B", 28)
    pdf.set_xy(20, 52)
    pdf.multi_cell(170, 12, "QAWS Aggregators")
    pdf.set_font("Body", "", 14)
    pdf.set_xy(20, 80)
    pdf.multi_cell(
        170,
        8,
        "App Store and Google Play copy, written so reviewers can approve the listing and the binary.",
    )
    pdf.set_font("Body", "", 11)
    pdf.set_xy(20, 112)
    pdf.multi_cell(
        170,
        7,
        "How to use: open this PDF, select a block under each field, copy, and paste into App Store Connect or Play Console. Character counts are already inside the limits.",
    )
    pdf.set_xy(20, 228)
    pdf.set_font("Body", "B", 12)
    pdf.cell(0, 7, "Bundle ID")
    pdf.set_xy(20, 236)
    pdf.set_font("Body", "", 11)
    pdf.cell(0, 7, "com.qaws.aggregator")
    pdf.set_xy(20, 248)
    pdf.set_font("Body", "B", 12)
    pdf.cell(0, 7, "Category  ·  Age")
    pdf.set_xy(20, 256)
    pdf.set_font("Body", "", 11)
    pdf.cell(0, 7, "Business  ·  Apple 4+  ·  Play Everyone")


def h1(pdf: Doc, text: str) -> None:
    pdf.ln(4)
    pdf.set_font("Body", "B", 16)
    pdf.set_text_color(*TEAL)
    pdf.multi_cell(0, 8, text)
    pdf.set_draw_color(*ACCENT)
    pdf.set_line_width(0.6)
    y = pdf.get_y()
    pdf.line(16, y, 80, y)
    pdf.ln(4)
    pdf.set_text_color(*INK)


def h2(pdf: Doc, text: str) -> None:
    pdf.ln(2)
    pdf.set_font("Body", "B", 12)
    pdf.set_text_color(*ACCENT)
    pdf.multi_cell(0, 7, text)
    pdf.set_text_color(*INK)
    pdf.ln(1)


def body(pdf: Doc, text: str) -> None:
    pdf.set_font("Body", "", 10.5)
    pdf.set_text_color(*INK)
    pdf.multi_cell(0, 6, text)
    pdf.ln(2)


def bullet(pdf: Doc, text: str) -> None:
    pdf.set_font("Body", "", 10.5)
    pdf.set_text_color(*INK)
    x = pdf.get_x()
    pdf.cell(6, 6, "•")
    pdf.multi_cell(0, 6, text)
    pdf.set_x(x)


def field(pdf: Doc, label: str, value: str, limit: Optional[int] = None) -> None:
    n = _count(value)
    suffix = f"  ·  {n} characters" if limit is None else f"  ·  {n}/{limit} characters"
    pdf.set_fill_color(*TEAL)
    pdf.set_text_color(*WHITE)
    pdf.set_font("Body", "B", 10)
    pdf.multi_cell(0, 7, f"  {label}{suffix}", fill=True)
    pdf.set_fill_color(*BOX)
    pdf.set_text_color(*INK)
    pdf.set_font("Body", "", 10.5)
    pdf.set_x(16)
    # padding box
    pdf.multi_cell(178, 6.2, value, fill=True)
    pdf.ln(5)


def note(pdf: Doc, text: str) -> None:
    pdf.set_font("Body", "", 9.5)
    pdf.set_text_color(*MUTED)
    pdf.multi_cell(0, 5.5, text)
    pdf.set_text_color(*INK)
    pdf.ln(2)


def build() -> None:
    pdf = Doc(format="A4", unit="mm")
    pdf.set_auto_page_break(auto=True, margin=18)
    pdf.set_left_margin(16)
    pdf.set_right_margin(16)
    add_fonts(pdf)
    pdf.set_title("QAWS Aggregators — App Store and Play Store listing")
    pdf.set_author("QAWS")

    cover(pdf)

    pdf.add_page()
    h1(pdf, "Before you paste (approval rules)")
    body(
        pdf,
        "Both stores reject listings that over-claim, hide how accounts work, or mismatch the screens in the binary. This copy matches what the app actually does.",
    )
    bullet(pdf, "Staff register on the website. The app is login + orders, not a public sign-up marketplace.")
    bullet(pdf, "Users view orders, open details, look up an order by ID, attach ticket photos, and mark complete.")
    bullet(pdf, "Do not call this a food delivery or customer ordering app. Reviewers will reject that.")
    bullet(pdf, "Do not name other delivery brands in the listing (trademark risk).")
    bullet(pdf, "You must publish a live Privacy Policy URL and give reviewers a working demo login.")
    bullet(pdf, "Replace every [BRACKET] placeholder before you submit.")
    pdf.ln(1)
    h2(pdf, "URLs to fill in both consoles")
    field(pdf, "Marketing / website", "https://www.freshhouse.com.sa")
    field(pdf, "Privacy policy URL (required)", "https://www.freshhouse.com.sa/[PRIVACY-PATH]")
    field(pdf, "Support URL (required)", "https://www.freshhouse.com.sa/[SUPPORT-PATH]")
    field(pdf, "Support email", "[SUPPORT@YOURDOMAIN]")

    pdf.add_page()
    h1(pdf, "Apple App Store Connect")
    h2(pdf, "App Information")
    field(pdf, "Name", IOS_NAME, 30)
    field(pdf, "Subtitle", IOS_SUBTITLE, 30)
    field(pdf, "Promotional Text (can update without a new binary)", IOS_PROMO, 170)
    field(pdf, "Keywords (comma-separated, no spaces after commas)", IOS_KEYWORDS, 100)
    note(
        pdf,
        "Keywords omit the app name and category. Apple already indexes those. Do not add competitor brand names.",
    )
    field(pdf, "Primary category", "Business")
    field(pdf, "Secondary category", "Productivity")
    field(pdf, "Age rating", "4+")
    field(pdf, "Copyright", "© 2026 QAWS")
    field(
        pdf,
        "Export compliance / encryption",
        "No, the app only uses standard HTTPS. ITSAppUsesNonExemptEncryption = false.",
    )

    h2(pdf, "Description")
    field(pdf, "Description (English)", DESCRIPTION, 4000)

    h2(pdf, "What's New")
    field(pdf, "What's New — version 1.0.0", WHATS_NEW, 4000)

    pdf.add_page()
    h1(pdf, "Google Play Console")
    field(pdf, "App name", PLAY_NAME, 30)
    field(pdf, "Short description", PLAY_SHORT, 80)
    field(pdf, "Full description", DESCRIPTION, 4000)
    field(pdf, "Application category", "Business")
    field(pdf, "Tags (Play, pick up to 5)", "Business, Productivity, Tools")
    field(pdf, "Email (store contact)", "[SUPPORT@YOURDOMAIN]")
    field(pdf, "Phone (optional)", "[OPTIONAL]")
    field(pdf, "Website", "https://www.freshhouse.com.sa")
    field(
        pdf,
        "Store listing type",
        "This is a production staff app. Do not tick 'internal testing only' if you want a public listing. Use Internal testing first, then Production.",
    )

    h2(pdf, "Play — What's new (release notes)")
    field(pdf, "Release notes — 1.0.0", WHATS_NEW, 500)

    pdf.add_page()
    h1(pdf, "App Review notes (paste into both stores)")
    note(pdf, "App Store Connect → App Review Information → Notes. Play Console → Policy → App access / instructions.")
    field(pdf, "Review notes", REVIEW_NOTES)

    h2(pdf, "Demo access (fill before submit)")
    field(pdf, "Demo username", "[ADD REVIEWER USERNAME]")
    field(pdf, "Demo password", "[ADD REVIEWER PASSWORD]")
    field(pdf, "Demo POS / session", "[ADD OPEN POS NAME]")
    field(pdf, "Demo order ID that returns details", "[ADD NUMERIC ORDER ID e.g. 875503]")

    pdf.add_page()
    h1(pdf, "Privacy labels (must match the app)")
    h2(pdf, "Apple Privacy Nutrition Label")
    body(pdf, "Data not used for tracking. Data not sold. Linked to the staff identity.")
    bullet(pdf, "User ID — collected, linked, used for App Functionality (sign-in).")
    bullet(pdf, "Photos or Videos — collected, linked, used for App Functionality (order tickets).")
    bullet(pdf, "Product Interaction / diagnostics — only if you later add analytics. Currently: do not declare analytics.")
    pdf.ln(1)
    h2(pdf, "Google Play Data safety")
    bullet(pdf, "Collected: account info (user ID / username), photos (order tickets).")
    bullet(pdf, "Purpose: App functionality. Not used for advertising, not sold, not shared for ads.")
    bullet(pdf, "Encrypted in transit: Yes (HTTPS).")
    bullet(pdf, "Users can request deletion: Yes, via the company website / manager (describe this on the privacy page).")
    bullet(pdf, "Data is required for the app to work (cannot opt out of account + ticket photos).")

    h2(pdf, "Permissions explanation (Play App content / Sensitive permissions)")
    field(
        pdf,
        "Camera",
        "Staff photograph POS and delivery-platform tickets and attach them to a specific order so it can be marked complete.",
    )
    field(
        pdf,
        "Photos / media",
        "Staff may pick an existing ticket photo from the library and attach only the images they choose. The app does not upload the rest of the library.",
    )

    pdf.add_page()
    h1(pdf, "Questionnaires that often cause rejection")
    h2(pdf, "Apple")
    bullet(pdf, "Login required? Yes — staff accounts created on the website.")
    bullet(pdf, "Provide a demo account. Do not submit without one.")
    bullet(pdf, "Does the app use encryption other than HTTPS? No.")
    bullet(pdf, "Advertising Identifier / tracking? No. Do not enable ATT.")
    bullet(pdf, "Made for Kids? No.")
    bullet(pdf, "Uses HealthKit, HomeKit, or third-party login (Google/Facebook)? No.")
    bullet(pdf, "Content rights: you own the QAWS name and icon. Do not show other companies' logos in screenshots.")
    pdf.ln(1)
    h2(pdf, "Google Play")
    bullet(pdf, "Target audience: 18+ workplace staff is fine; content rating Everyone is still OK.")
    bullet(pdf, "News app / COVID / government? No.")
    bullet(pdf, "Financial features / crypto / gambling? No.")
    bullet(pdf, "User-generated public content? No. Photos stay inside the staff account.")
    bullet(pdf, "Foreground location? No.")
    bullet(pdf, "Restricted permissions: Camera — declare the ticket-photo use case above.")
    bullet(pdf, "Data safety form must match this PDF. Mismatched forms are a common reject.")

    h1(pdf, "Screenshots — captions (optional)")
    body(pdf, "Use 6.7-inch iPhone and Pixel-class Android shots. No status-bar debug banners. Suggested captions:")
    field(pdf, "Caption 1", "Sign in with your staff account")
    field(pdf, "Caption 2", "See the orders that still need work")
    field(pdf, "Caption 3", "Open full order details, including order ID")
    field(pdf, "Caption 4", "Look up any order by ID")
    field(pdf, "Caption 5", "Attach ticket photos and mark complete")

    pdf.add_page()
    h1(pdf, "Submit checklist")
    bullet(pdf, "Privacy Policy page is live (not a Google Doc, not a 404).")
    bullet(pdf, "Support URL and email work.")
    bullet(pdf, "Demo username, password, open POS, and a working order ID are in Review notes.")
    bullet(pdf, "Login screen is not stuck on a previous device account.")
    bullet(pdf, "Look-up-order flow works with the demo order ID.")
    bullet(pdf, "Camera / photos purpose strings match the live Info.plist.")
    bullet(pdf, "App icon is not the default Flutter icon. Launch image is not the Flutter placeholder.")
    bullet(pdf, "Play: AAB signed with the upload keystore; Data safety form saved.")
    bullet(pdf, "App Store: encryption question answered No (HTTPS only).")
    bullet(pdf, "Screenshots show the real English UI, no lorem ipsum, no competitor logos.")
    pdf.ln(4)
    h2(pdf, "One extra step that prevents login-related rejection")
    body(
        pdf,
        "Apple Guideline 5.1.1: if the app has a login screen, reviewers must understand how a user gets an account. This listing already says they register on the website. In Review notes, put the exact registration URL. If you can, add a “Create account” link on the login screen that opens that URL.",
    )
    pdf.ln(6)
    pdf.set_font("Body", "B", 11)
    pdf.set_text_color(*TEAL)
    pdf.multi_cell(0, 7, "End of pack — paste the shaded boxes only. Leave this commentary out of the stores.")

    pdf.output(OUT)
    print(f"Wrote {OUT}")
    print(f"iOS name {len(IOS_NAME)}/30")
    print(f"iOS subtitle {len(IOS_SUBTITLE)}/30")
    print(f"iOS promo {len(IOS_PROMO)}/170")
    print(f"iOS keywords {len(IOS_KEYWORDS)}/100")
    print(f"Play name {len(PLAY_NAME)}/30")
    print(f"Play short {len(PLAY_SHORT)}/80")
    print(f"Description {len(DESCRIPTION)}/4000")


if __name__ == "__main__":
    build()
