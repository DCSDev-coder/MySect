#!/usr/bin/env python3
"""
Generate executive-tier PDF for MYSECT_PROJECT_REQUIREMENTS.pdf (v3.0)
Incorporating self-hosted MinIO architecture and real-world partner secretary requirements.
"""

from pathlib import Path
from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import mm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, PageBreak, Table, TableStyle, Image, HRFlowable
)
from reportlab.pdfgen import canvas

ROOT = Path('/Users/marketingdeveloper/DCStack_Development/MySect')
PDF_OUTPUT = ROOT / 'tmp/MYSECT_PROJECT_REQUIREMENTS.pdf'
LOGO_PATH = ROOT / 'mysect_admin/public/mysect_main_logo.png'

# Color Palette (MySect Corporate Theme)
NAVY_PRIMARY = colors.HexColor('#0F2D59')
NAVY_DARK = colors.HexColor('#091D3A')
NAVY_LIGHT = colors.HexColor('#EBF3FA')
BLUE_ACCENT = colors.HexColor('#1D6FA5')
TEAL_ACCENT = colors.HexColor('#0A7E8C')
TEAL_LIGHT = colors.HexColor('#E6F5F7')
AMBER_ACCENT = colors.HexColor('#D97706')
AMBER_LIGHT = colors.HexColor('#FEF3C7')
RED_ACCENT = colors.HexColor('#B91C1C')
SLATE_BG = colors.HexColor('#F8FAFC')
SLATE_ALT = colors.HexColor('#F1F5F9')
BORDER_COLOR = colors.HexColor('#CBD5E1')
BORDER_LIGHT = colors.HexColor('#E2E8F0')
TEXT_PRIMARY = colors.HexColor('#1E293B')
TEXT_MUTED = colors.HexColor('#64748B')
WHITE = colors.white

PAGE_W, PAGE_H = A4
MARGIN_X = 14 * mm
MARGIN_Y = 15 * mm
CONTENT_W = PAGE_W - (2 * MARGIN_X)


class NumberedCanvas(canvas.Canvas):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._saved_page_states = []

    def showPage(self):
        self._saved_page_states.append(dict(self.__dict__))
        self._startPage()

    def save(self):
        num_pages = len(self._saved_page_states)
        for state in self._saved_page_states:
            self.__dict__.update(state)
            self.draw_page_decorations(num_pages)
            canvas.Canvas.showPage(self)
        canvas.Canvas.save(self)

    def draw_page_decorations(self, page_count):
        if self._pageNumber == 1:
            return

        self.saveState()
        self.setFont("Helvetica-Bold", 8)
        self.setFillColor(NAVY_PRIMARY)
        self.drawString(MARGIN_X, PAGE_H - 11.5 * mm, "MYSECT ENTERPRISE PLATFORM")
        self.setFont("Helvetica", 8)
        self.setFillColor(TEXT_MUTED)
        self.drawRightString(PAGE_W - MARGIN_X, PAGE_H - 11.5 * mm, "Requirements & Architectural Blueprint (v3.0)")

        self.setStrokeColor(BORDER_LIGHT)
        self.setLineWidth(0.75)
        self.line(MARGIN_X, PAGE_H - 13 * mm, PAGE_W - MARGIN_X, PAGE_H - 13 * mm)
        self.line(MARGIN_X, 12 * mm, PAGE_W - MARGIN_X, 12 * mm)

        self.setFont("Helvetica", 8)
        self.setFillColor(TEXT_MUTED)
        self.drawString(MARGIN_X, 8 * mm, "CONFIDENTIAL — STRICTLY FOR INTERNAL & STAKEHOLDER REVIEW")

        self.setFont("Helvetica-Bold", 8)
        self.setFillColor(NAVY_PRIMARY)
        self.drawRightString(PAGE_W - MARGIN_X, 8 * mm, f"Page {self._pageNumber} of {page_count}")
        self.restoreState()


def build_pdf():
    doc = SimpleDocTemplate(
        str(PDF_OUTPUT),
        pagesize=A4,
        leftMargin=MARGIN_X,
        rightMargin=MARGIN_X,
        topMargin=MARGIN_Y,
        bottomMargin=MARGIN_Y,
    )

    base = getSampleStyleSheet()
    s_cover_title = ParagraphStyle('CoverTitle', parent=base['Normal'], fontName='Helvetica-Bold', fontSize=24, leading=29, textColor=NAVY_DARK, spaceAfter=4)
    s_cover_sub = ParagraphStyle('CoverSub', parent=base['Normal'], fontName='Helvetica', fontSize=12, leading=16, textColor=BLUE_ACCENT, spaceAfter=10)
    s_h1 = ParagraphStyle('H1', parent=base['Normal'], fontName='Helvetica-Bold', fontSize=13, leading=16.5, textColor=NAVY_PRIMARY, spaceBefore=10, spaceAfter=4, keepWithNext=True)
    s_h2 = ParagraphStyle('H2', parent=base['Normal'], fontName='Helvetica-Bold', fontSize=9.8, leading=13, textColor=BLUE_ACCENT, spaceBefore=7, spaceAfter=3, keepWithNext=True)
    s_body = ParagraphStyle('Body', parent=base['Normal'], fontName='Helvetica', fontSize=8.4, leading=12, textColor=TEXT_PRIMARY, spaceAfter=4.5)
    s_muted = ParagraphStyle('Muted', parent=s_body, fontSize=7.8, leading=10.8, textColor=TEXT_MUTED)
    s_bullet = ParagraphStyle('Bullet', parent=s_body, leftIndent=10, bulletIndent=2, spaceAfter=2.8)
    s_callout = ParagraphStyle('Callout', parent=base['Normal'], fontName='Helvetica', fontSize=8, leading=11.4, textColor=NAVY_DARK)
    s_cell = ParagraphStyle('Cell', parent=base['Normal'], fontName='Helvetica', fontSize=7.5, leading=10.2, textColor=TEXT_PRIMARY)
    s_cell_b = ParagraphStyle('CellB', parent=s_cell, fontName='Helvetica-Bold', textColor=NAVY_DARK)
    s_th = ParagraphStyle('TH', parent=base['Normal'], fontName='Helvetica-Bold', fontSize=7.8, leading=10.5, textColor=WHITE)

    story = []

    # =========================================================================
    # PAGE 1: COVER
    # =========================================================================
    story.append(Spacer(1, 5 * mm))
    if LOGO_PATH.exists():
        img = Image(str(LOGO_PATH), width=54 * mm, height=35 * mm)
        img.hAlign = 'LEFT'
        story.append(img)
    else:
        story.append(Paragraph("<b>MySect</b>", s_cover_title))

    story.append(Spacer(1, 5 * mm))
    story.append(Paragraph("MYSECT ENTERPRISE PLATFORM", s_cover_title))
    story.append(Paragraph("Project Requirements, Secretarial Workflows & Architectural Blueprint", s_cover_sub))
    story.append(HRFlowable(width="100%", thickness=2.5, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=9))

    exec_html = """
    <b>Executive Mission:</b> MySect is a regulatory-compliant Malaysian company-secretary (CoSec) platform operating under the
    <b>Companies Act 2016</b> and <b>SSM</b> guidelines. Built on 100% self-hosted DCS infrastructure (Windows Server + Docker + MySQL + MinIO),
    MySect focuses on <b>frictionless client web onboarding, automated statutory reminders (Annual Return &amp; 18-Month First Audit),
    flexible firm-managed document exchange, multi-branch team visibility, Firm Accounts/SOA clearance, and 10-year compressed archiving</b>.
    """
    exec_box = Table([[Paragraph(exec_html, s_callout)]], colWidths=[CONTENT_W])
    exec_box.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), NAVY_LIGHT),
        ('BOX', (0, 0), (-1, -1), 1, BLUE_ACCENT),
        ('LINEBEFORE', (0, 0), (0, -1), 4, NAVY_PRIMARY),
        ('TOPPADDING', (0, 0), (-1, -1), 7), ('BOTTOMPADDING', (0, 0), (-1, -1), 7),
        ('LEFTPADDING', (0, 0), (-1, -1), 10), ('RIGHTPADDING', (0, 0), (-1, -1), 10),
    ]))
    story.append(exec_box)
    story.append(Spacer(1, 5 * mm))

    meta_data = [
        [Paragraph("Document Reference:", s_cell_b), Paragraph("SEC-REQ-2026-V3", s_cell), Paragraph("Target Delivery:", s_cell_b), Paragraph("Q1 2027 (12-Week MVP)", s_cell)],
        [Paragraph("Effective Date:", s_cell_b), Paragraph("4 December 2026", s_cell), Paragraph("Platform Products:", s_cell_b), Paragraph("Client App + Web Onboard, Secretary, Admin", s_cell)],
        [Paragraph("Classification:", s_cell_b), Paragraph("<font color='#B91C1C'><b>STRICTLY CONFIDENTIAL</b></font>", s_cell), Paragraph("Hosting Model:", s_cell_b), Paragraph("100% Self-Hosted Windows Server (Docker)", s_cell)],
        [Paragraph("Database &amp; Storage:", s_cell_b), Paragraph("MySQL 8.4 LTS + MinIO S3 (Compressed Archive)", s_cell), Paragraph("AI Gateway:", s_cell_b), Paragraph("Local OSS (DeepSeek/Qwen) + Gemini Adapter", s_cell)],
    ]
    meta_table = Table(meta_data, colWidths=[37 * mm, 53 * mm, 36 * mm, 55 * mm])
    meta_table.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), SLATE_BG),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR),
        ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('TOPPADDING', (0, 0), (-1, -1), 5), ('BOTTOMPADDING', (0, 0), (-1, -1), 5),
        ('LEFTPADDING', (0, 0), (-1, -1), 7), ('RIGHTPADDING', (0, 0), (-1, -1), 7),
    ]))
    story.append(meta_table)
    story.append(Spacer(1, 5 * mm))

    arch_html = """
    <b>Core Ecosystem Architecture (Self-Hosted On-Premise):</b><br/>
    • <b>Client Tier:</b> Flutter Mobile App (<code>mysect_app</code>) + Web Onboarding Link • Flutter Desktop/Web (<code>mysect_secretary</code>) • React/Vite (<code>mysect_admin</code>)<br/>
    • <b>Core Backend &amp; Workers:</b> Unified REST/WS API (<code>mysect_backend</code>) + Background Worker (Director Email Reminders &amp; Compressed Archiver)<br/>
    • <b>Data &amp; Storage:</b> Self-Hosted MySQL 8.4 LTS (<code>mysect_database</code>) • Self-Hosted MinIO S3 Storage (<code>mysect_storage</code>) — Zero external cloud lock-in<br/>
    • <b>Governance &amp; Compliance:</b> 100% Malaysian Data Residency (PDPA Section 129) • AES-256 Encryption • 5-Min Pre-Signed URLs • Immutable Audit Logs
    """
    arch_box = Table([[Paragraph(arch_html, s_callout)]], colWidths=[CONTENT_W])
    arch_box.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), SLATE_ALT),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR),
        ('LINEBEFORE', (0, 0), (0, -1), 4, BLUE_ACCENT),
        ('TOPPADDING', (0, 0), (-1, -1), 7), ('BOTTOMPADDING', (0, 0), (-1, -1), 7),
        ('LEFTPADDING', (0, 0), (-1, -1), 10), ('RIGHTPADDING', (0, 0), (-1, -1), 10),
    ]))
    story.append(arch_box)
    story.append(Spacer(1, 6 * mm))
    story.append(Paragraph("<b>Intended Stakeholders:</b> Project Owner, Executive Board, Lead Architect, Engineering Team (Flutter, React, Backend), Compliance Advisors, and Partner Secretarial Firms (MAICSA / MIA).", s_muted))
    story.append(PageBreak())

    # =========================================================================
    # PAGE 2: ARCHITECTURE & INFRASTRUCTURE
    # =========================================================================
    story.append(Paragraph("1. Architectural Strategy &amp; Self-Hosted Infrastructure", s_h1))
    story.append(HRFlowable(width="100%", thickness=1, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=6))

    story.append(Paragraph("1.1 Tri-Frontend Topology &amp; Web Onboarding", s_h2))
    ft_data = [
        [Paragraph("Product", s_th), Paragraph("Stack", s_th), Paragraph("Form Factor", s_th), Paragraph("Architectural &amp; Operational Justification", s_th)],
        [Paragraph("Customer App<br/>(<code>mysect_app</code>)", s_cell_b), Paragraph("Flutter 3.x + Web Link", s_cell), Paragraph("iOS / Android + Web Onboard", s_cell), Paragraph("New prospects register via a Boss-sent web link before downloading the app. Approved directors use the mobile app for SOA viewing, alerts, and secure document exchange.", s_cell)],
        [Paragraph("Secretary Workspace<br/>(<code>mysect_secretary</code>)", s_cell_b), Paragraph("Flutter 3.x Desktop/Web", s_cell), Paragraph("Desktop (Win/Mac) &amp; Web", s_cell), Paragraph("High-density desktop workspace for multi-branch teams, A–Z/multi-facet company filters, template library, statutory reminders, and Firm Accounts/SOA clearance.", s_cell)],
        [Paragraph("Platform Admin<br/>(<code>mysect_admin</code>)", s_cell_b), Paragraph("React 18 + Vite", s_cell), Paragraph("Desktop Web", s_cell), Paragraph("DCS platform super-admin portal for onboarding secretary firms, managing subscriptions, platform policies, escalations, and system-wide audit oversight.", s_cell)],
    ]
    ft = Table(ft_data, colWidths=[35 * mm, 29 * mm, 33 * mm, 84 * mm])
    ft.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), NAVY_PRIMARY),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR), ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, SLATE_BG]),
        ('TOPPADDING', (0, 0), (-1, -1), 4), ('BOTTOMPADDING', (0, 0), (-1, -1), 4),
        ('LEFTPADDING', (0, 0), (-1, -1), 5), ('RIGHTPADDING', (0, 0), (-1, -1), 5),
    ]))
    story.append(ft)

    story.append(Paragraph("1.2 Unified Backend, MySQL 8.4 LTS &amp; Multi-Branch Security", s_h2))
    story.append(Paragraph("• <b>Single API Gatekeeper (<code>mysect_backend</code>):</b> All clients connect via HTTPS <code>/api/v1/*</code>. Direct database access from clients is prohibited.", s_bullet))
    story.append(Paragraph("• <b>Multi-Tenant Isolation + Multi-Branch Sharing:</b> Strict separation between different secretarial firms (<code>firm_id</code>). Within a firm, all branches share full visibility of companies and case histories, while highlighting the assigned <b>PIC</b> and logging the exact <code>acted_by_user_id</code> on every transaction.", s_bullet))
    story.append(Paragraph("• <b>Dedicated MySQL 8.4 LTS:</b> Enforces ACID transactions for SOA balances, credit holds, statutory anchor dates, and document metadata. phpMyAdmin is strictly for local dev and never exposed publicly.", s_bullet))

    story.append(Paragraph("1.3 Self-Hosted MinIO S3 Storage &amp; 10-Year Compressed Archiving", s_h2))
    story.append(Paragraph(
        "Following review of external cloud quotations (which imposed 36-month lock-ins and RM 33,000+ in consulting/support overhead), "
        "MySect deploys <b>Self-Hosted MinIO (S3-Compatible Object Storage)</b> inside Docker on DCS's Windows Server host. "
        "Binary PDFs and IC scans are never stored in MySQL; access is strictly via <b>5-minute pre-signed URLs</b>.",
        s_body
    ))
    story.append(Paragraph(
        "• <b>10-Year Cold Compression:</b> When a company is marked <b>Signed Off</b>, the background worker automatically bundles its files into an encrypted compressed archive (<code>.tar.zst</code> / <code>.zip</code>, reducing storage by 30–60%) for 10+ year retention, with on-demand unpack/restore for authorized secretaries.",
        s_bullet
    ))

    story.append(Paragraph("1.4 Windows Server Docker Deployment", s_h2))
    story.append(Paragraph(
        "Production containers (<code>mysect-backend</code>, <code>mysect-worker</code>, <code>mysect-database</code>, <code>mysect-storage</code>, <code>mysect-admin</code>, <code>mysect-secretary-web</code>, <code>mysect-reverse-proxy</code>) run on a supported Linux container subsystem (WSL2 Ubuntu LTS or Hyper-V Linux VM running Docker CE). Docker Desktop is prohibited for production.",
        s_body
    ))
    story.append(PageBreak())

    # =========================================================================
    # PAGE 3: REAL-WORLD SECRETARIAL WORKFLOWS (PARTNER MEETING REQUIREMENTS)
    # =========================================================================
    story.append(Paragraph("2. Core Secretarial Operations &amp; Partner Requirements", s_h1))
    story.append(HRFlowable(width="100%", thickness=1, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=6))

    story.append(Paragraph("2.1 New Company Registration (Web Link ➔ Boss Approval ➔ App Login)", s_h2))
    story.append(Paragraph("1. <b>Invite Link:</b> Boss sends a firm registration web link via WhatsApp/email to the new client.", s_bullet))
    story.append(Paragraph("2. <b>Pre-App Submission:</b> Client creates an account on the web page, submits company details, and uploads initial NRIC/docs.", s_bullet))
    story.append(Paragraph("3. <b>Boss Review &amp; PIC Assignment:</b> Boss reviews the submission, clicks <b>Approve</b>, assigns a Branch and Person In Charge (PIC).", s_bullet))
    story.append(Paragraph("4. <b>App Activation:</b> Client receives notification to download <code>mysect_app</code> and log in. Entire team across all branches can view the dossier with full per-transaction actor tracking.", s_bullet))

    story.append(Paragraph("2.2 Crucial Statutory Reminders, Direct Director Emails &amp; Filtering", s_h2))
    story.append(Paragraph("• <b>Two Core Anchor Dates:</b> (1) <b>Annual Return (S68)</b> anchored to Incorporation/Establishment Date; (2) <b>First Audit</b> anchored to First 18 Months from Incorporation.", s_bullet))
    story.append(Paragraph("• <b>Configurable Multi-Trigger Schedules:</b> Firms configure multiple reminder intervals per filing type (e.g., 60, 30, 14, and 7 days before due date) and open submissions <b>at least 2 months early</b>.", s_bullet))
    story.append(Paragraph("• <b>Direct Email to Directors:</b> Reminders dispatch directly via email to all registered company directors (with PIC CC'd) alongside in-app alerts.", s_bullet))
    story.append(Paragraph("• <b>Preference-Based Filtering:</b> Includes an <b>A–Z Alphabet Quick Bar</b> plus multi-facet filters (Status, Branch, PIC, Due Month, Credit Hold, SSM No.).", s_bullet))

    story.append(Paragraph("2.3 Dynamic Document Exchange, Templates, Statuses &amp; LHDN Stamping", s_h2))
    story.append(Paragraph("• <b>No Hardcoded SSM Forms:</b> Because resolutions and borang (e.g., Borang S68) change frequently, MySect focuses on secure <b>file storage and dynamic exchange</b>. Firms maintain their own soft-copy template library and attach custom document requests per case.", s_bullet))
    story.append(Paragraph("• <b>LHDN Stamping:</b> No digital stamp generator is built in-app, as official stamping (<i>cop</i>) is issued by LHDN. MySect tracks <code>Pending LHDN Stamp</code> ➔ <code>Stamped Copy Uploaded</code>.", s_bullet))
    story.append(Paragraph("• <b>3 Company Lifecycle Statuses:</b> <b>Active</b> (full reminders &amp; billing), <b>Dormant</b> (flagged dormant, statutory reminders active), and <b>Signed Off</b> (read-only, reminders stopped, auto-compressed for 10-year retention).", s_bullet))

    story.append(Paragraph("2.4 Firm Accounts / SOA, RM 3,000 Credit Limit &amp; RM 5,000 SSM Compound", s_h2))
    soa_html = """
    <b>Billing Clearance &amp; Statutory Penalty Controls (Inside Secretary Workspace — Accounts / Boss Role):</b><br/>
    • <b>SOA &amp; Payment Clearance Gate:</b> Firm Accounts issues SOAs and verifies client payment proofs. Once Accounts marks a submission <b>Payment Cleared</b>, the assigned Secretary's screen updates to <i>Ready to Proceed</i>.<br/>
    • <b>Configurable Credit Limit (Default RM 3,000):</b> Set at firm level (with optional per-company overrides). At 80% (RM 2,400), an amber warning appears. At &gt;= RM 3,000, the company enters <b>CREDIT HOLD</b> on both Client App and Secretary Workspace until settled or overridden by the Boss (audit-logged).<br/>
    • <b>Permanent SSM Compound Reference (RM 5,000):</b> (1) All pre-due reminders display the statutory RM 5,000 late-compound warning to urge director action; (2) Overdue filings auto-flag <b>OVERDUE — COMPOUND RISK</b>, allowing staff to log official SSM compound notices (default RM 5,000, editable on appeal), attach SSM letters, track payment/appeal status, and add paid disbursements to the client SOA.
    """
    soa_box = Table([[Paragraph(soa_html, s_callout)]], colWidths=[CONTENT_W])
    soa_box.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), AMBER_LIGHT),
        ('BOX', (0, 0), (-1, -1), 1, AMBER_ACCENT),
        ('LINEBEFORE', (0, 0), (0, -1), 4, AMBER_ACCENT),
        ('TOPPADDING', (0, 0), (-1, -1), 6), ('BOTTOMPADDING', (0, 0), (-1, -1), 6),
        ('LEFTPADDING', (0, 0), (-1, -1), 10), ('RIGHTPADDING', (0, 0), (-1, -1), 10),
    ]))
    story.append(soa_box)

    story.append(Paragraph("2.5 High-Volume Chat &amp; Inbox Filtering (400+ Client Companies)", s_h2))
    story.append(Paragraph("• <b>Topic / Case-Based Threads:</b> Chats tie to a specific <b>Company + Topic</b> (e.g., Annual Return 2026, SOA Payment) and move out of the active inbox once marked <b>Resolved</b>.", s_bullet))
    story.append(Paragraph("• <b>Smart Action Tabs:</b> Defaults to <b>My Assigned (PIC)</b> (with 1-click <b>All Firm / All Branches</b> switch), plus <b>Needs Reply</b>, <b>Waiting on Client</b>, <b>Urgent / Due Soon</b>, <b>SOA / Credit Hold</b>, and <b>Resolved</b>.", s_bullet))
    story.append(Paragraph("• <b>4-Layer Filters &amp; Internal Notes:</b> A–Z Quick Bar, Branch, PIC, Category Tag, Company Status, full-text search, plus hidden yellow <b>Internal Team Notes (<code>@Boss</code> / <code>@Accounts</code>)</b> inside client threads.", s_bullet))
    story.append(PageBreak())

    # =========================================================================
    # PAGE 4: AI STRATEGY & ECONOMIC MODEL
    # =========================================================================
    story.append(Paragraph("3. Artificial Intelligence Strategy &amp; Economic Model", s_h1))
    story.append(HRFlowable(width="100%", thickness=1, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=6))

    story.append(Paragraph(
        "MySect connects to AI via a provider-agnostic OpenAI-compatible gateway (<code>/v1/chat/completions</code>), allowing seamless switching between "
        "low-cost Cloud APIs for piloting and 100% Local On-Premise Open-Source models for strict Malaysian PDPA data sovereignty.",
        s_body
    ))

    ai_data = [
        [Paragraph("Model &amp; Engine", s_th), Paragraph("Tier", s_th), Paragraph("Cloud Pricing", s_th), Paragraph("Local Hardware", s_th), Paragraph("Est. Cost", s_th), Paragraph("Privacy &amp; Fitness", s_th)],
        [Paragraph("Google Gemini 2.0 / 1.5 Flash", s_cell_b), Paragraph("Cloud API", s_cell), Paragraph("In: $0.075/1M<br/>Out: $0.30/1M", s_cell), Paragraph("None", s_cell), Paragraph("$5–$20 / mo", s_cell), Paragraph("Fastest pilot option; native PDF reading. Requires DPA.", s_cell)],
        [Paragraph("DeepSeek-V3 / R1 API", s_cell_b), Paragraph("Cloud API", s_cell), Paragraph("In: $0.14/1M<br/>Out: $0.28/1M", s_cell), Paragraph("None", s_cell), Paragraph("$8–$30 / mo", s_cell), Paragraph("High reasoning value for structured summaries.", s_cell)],
        [Paragraph("DeepSeek-R1-8B / Qwen 2.5-7B", s_cell_b), Paragraph("Local Entry", s_cell), Paragraph("$0.00 (OSS)", s_cell), Paragraph("16GB RAM + CPU or RTX 3060", s_cell), Paragraph("$0–$350 once", s_cell), Paragraph("100% On-Premise PDPA. Good for basic Q&amp;A.", s_cell)],
        [Paragraph("DeepSeek-R1-14B / Qwen 2.5-14B", s_cell_b), Paragraph("Local Target", s_cell), Paragraph("$0.00 (OSS)", s_cell), Paragraph("32GB RAM + 1x RTX 4090 (24GB)", s_cell), Paragraph("~$1,600 once", s_cell), Paragraph("<b>Recommended Local Production.</b> Strong EN/BM accuracy.", s_cell)],
        [Paragraph("DeepSeek-R1-32B / Qwen 2.5-32B", s_cell_b), Paragraph("Local Scale", s_cell), Paragraph("$0.00 (OSS)", s_cell), Paragraph("64GB RAM + 2x RTX 4090 / A5000", s_cell), Paragraph("~$3,800 once", s_cell), Paragraph("Maximum legal reasoning fidelity for large firms.", s_cell)],
    ]
    ai_t = Table(ai_data, colWidths=[37 * mm, 20 * mm, 26 * mm, 33 * mm, 24 * mm, 41 * mm])
    ai_t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), NAVY_PRIMARY),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR), ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, SLATE_BG]),
        ('TOPPADDING', (0, 0), (-1, -1), 4), ('BOTTOMPADDING', (0, 0), (-1, -1), 4),
        ('LEFTPADDING', (0, 0), (-1, -1), 4.5), ('RIGHTPADDING', (0, 0), (-1, -1), 4.5),
    ]))
    story.append(ai_t)
    story.append(Spacer(1, 3 * mm))

    guard_html = """
    <b>Strict AI Safety Guardrails:</b> The AI assistant only summarizes dossiers and answers routine intake questions. It is strictly barred from
    lodging SSM filings, signing legal resolutions, modifying SOA balances, or reading data outside the active company's isolated context.
    """
    guard_box = Table([[Paragraph(guard_html, s_callout)]], colWidths=[CONTENT_W])
    guard_box.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), TEAL_LIGHT),
        ('BOX', (0, 0), (-1, -1), 1, TEAL_ACCENT),
        ('LINEBEFORE', (0, 0), (0, -1), 4, TEAL_ACCENT),
        ('TOPPADDING', (0, 0), (-1, -1), 6), ('BOTTOMPADDING', (0, 0), (-1, -1), 6),
        ('LEFTPADDING', (0, 0), (-1, -1), 10), ('RIGHTPADDING', (0, 0), (-1, -1), 10),
    ]))
    story.append(guard_box)

    story.append(Paragraph("4. Frontend Prototype Audit &amp; MVP Scope Boundary", s_h1))
    story.append(HRFlowable(width="100%", thickness=1, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=5))

    audit_data = [
        [Paragraph("Repo", s_th), Paragraph("Current State", s_th), Paragraph("Gaps &amp; Realignment Needed", s_th)],
        [Paragraph("<code>mysect_app</code><br/>(Client)", s_cell_b), Paragraph("Corporate theme, company switcher, S68 tracker, document tabs, mock chat.", s_cell), Paragraph("Prune scope creep (e-commerce, referrals, bank accounts). Add <b>Web Onboarding flow</b>, <b>SOA &amp; Credit Hold banner</b>, and real JWT API.", s_cell)],
        [Paragraph("<code>mysect_secretary</code><br/>(Secretary)", s_cell_b), Paragraph("Desktop top bar, intake queue, company dossier, credential profile.", s_cell), Paragraph("Prioritize Desktop/Web. Add <b>A–Z + Multi-Filters</b>, <b>Branch/PIC tagging</b>, <b>Firm Template Library</b>, <b>Accounts/SOA tab</b>, and <b>Compressed Archive restore</b>.", s_cell)],
        [Paragraph("<code>mysect_admin</code><br/>(Admin)", s_cell_b), Paragraph("React/Vite mock dashboard, firms, users, companies, escalations.", s_cell), Paragraph("Replace in-memory Vite middleware with real backend API, HTTP-only cookies, and strict audit gating on sensitive documents.", s_cell)],
    ]
    audit_t = Table(audit_data, colWidths=[30 * mm, 58 * mm, 93 * mm])
    audit_t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), NAVY_PRIMARY),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR), ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, SLATE_BG]),
        ('TOPPADDING', (0, 0), (-1, -1), 4), ('BOTTOMPADDING', (0, 0), (-1, -1), 4),
        ('LEFTPADDING', (0, 0), (-1, -1), 5), ('RIGHTPADDING', (0, 0), (-1, -1), 5),
    ]))
    story.append(audit_t)
    story.append(PageBreak())

    # =========================================================================
    # PAGE 5: 12-WEEK ROADMAP, ACCEPTANCE CRITERIA & SIGNOFF
    # =========================================================================
    story.append(Paragraph("5. Implementation Roadmap, Acceptance Gateways &amp; Signoff", s_h1))
    story.append(HRFlowable(width="100%", thickness=1, color=NAVY_PRIMARY, spaceBefore=2, spaceAfter=6))

    story.append(Paragraph("5.1 Twelve-Week Production MVP Schedule", s_h2))
    gantt_data = [
        [Paragraph("Workstream / Activity", s_th), Paragraph("W1-2", s_th), Paragraph("W3-4", s_th), Paragraph("W5-6", s_th), Paragraph("W7-8", s_th), Paragraph("W9-10", s_th), Paragraph("W11-12", s_th)],
        [Paragraph("Scope Freeze &amp; Partner Firm Signoff", s_cell_b), Paragraph("■■", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell)],
        [Paragraph("MySQL Schema, Docker &amp; Self-Hosted MinIO", s_cell_b), Paragraph("■", s_cell), Paragraph("■■", s_cell_b), Paragraph("■", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell)],
        [Paragraph("Multi-Tenant Auth, Branches &amp; RBAC Engine", s_cell_b), Paragraph("", s_cell), Paragraph("■■", s_cell_b), Paragraph("■■", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell)],
        [Paragraph("Web Onboarding Link &amp; Boss Approval Flow", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■■", s_cell_b), Paragraph("■", s_cell), Paragraph("", s_cell), Paragraph("", s_cell)],
        [Paragraph("Statutory Reminders &amp; Direct Director Emails", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■", s_cell), Paragraph("■■", s_cell_b), Paragraph("■", s_cell), Paragraph("", s_cell)],
        [Paragraph("Dynamic Document Exchange &amp; Template Library", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■■", s_cell_b), Paragraph("■", s_cell), Paragraph("", s_cell)],
        [Paragraph("Firm Accounts/SOA, RM 3k Limit &amp; RM 5k Compound", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■", s_cell), Paragraph("■■", s_cell_b), Paragraph("", s_cell)],
        [Paragraph("Client App &amp; Secretary Workspace Integration", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■", s_cell), Paragraph("■■", s_cell_b), Paragraph("■", s_cell)],
        [Paragraph("Compressed Archiving Worker &amp; Admin Portal", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■", s_cell), Paragraph("■■", s_cell_b)],
        [Paragraph("Security Hardening, Backup/Restore &amp; Pilot UAT", s_cell_b), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("", s_cell), Paragraph("■■", s_cell_b)],
    ]
    gantt_t = Table(gantt_data, colWidths=[73 * mm, 18 * mm, 18 * mm, 18 * mm, 18 * mm, 18 * mm, 18 * mm])
    gantt_t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), NAVY_PRIMARY),
        ('ALIGN', (1, 0), (-1, -1), 'CENTER'),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR), ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, SLATE_BG]),
        ('TEXTCOLOR', (1, 1), (-1, -1), BLUE_ACCENT),
        ('TOPPADDING', (0, 0), (-1, -1), 3.5), ('BOTTOMPADDING', (0, 0), (-1, -1), 3.5),
        ('LEFTPADDING', (0, 0), (0, -1), 5),
    ]))
    story.append(gantt_t)

    story.append(Paragraph("5.2 Pilot Acceptance Gateways", s_h2))
    story.append(Paragraph("1. <b>Multi-Tenant &amp; Multi-Branch Security:</b> Firm A cannot access Firm B; all branches within Firm A view shared dossiers with clear PIC &amp; actor audit logs.", s_bullet))
    story.append(Paragraph("2. <b>Web Onboarding to App Login:</b> New company registers via link, Boss approves &amp; assigns PIC, client logs into mobile app.", s_bullet))
    story.append(Paragraph("3. <b>Statutory Reminders:</b> Annual Return (establishment date) &amp; First Audit (18-month) reminders fire at configured intervals (60+ days early) via direct director email.", s_bullet))
    story.append(Paragraph("4. <b>Dynamic Document Vault:</b> Firm manages its own templates, uploads soft copies &amp; LHDN stamped copies, served via 5-minute pre-signed URLs.", s_bullet))
    story.append(Paragraph("5. <b>SOA, Credit Hold &amp; Compound Controls:</b> Accounts clears payments; balances &gt;= RM 3,000 trigger Credit Hold (Boss Override logged); overdue filings flag RM 5,000 SSM compound risk.", s_bullet))
    story.append(Paragraph("6. <b>10-Year Compressed Archiving &amp; DR:</b> Signed Off companies auto-compress in MinIO with on-demand restore; MySQL/MinIO survive restarts with tested backup RTO &lt; 30m.", s_bullet))

    story.append(Paragraph("5.3 Governance &amp; Document Signoff", s_h2))
    sign_data = [
        [Paragraph("Role", s_th), Paragraph("Stakeholder", s_th), Paragraph("Organization / Title", s_th), Paragraph("Date", s_th), Paragraph("Status", s_th)],
        [Paragraph("Project Sponsor", s_cell_b), Paragraph("Executive Leadership", s_cell), Paragraph("MySect Platform Board", s_cell), Paragraph("____/____/2026", s_cell), Paragraph("<code>[ PENDING ]</code>", s_cell_b)],
        [Paragraph("Lead Architect", s_cell_b), Paragraph("Engineering Lead", s_cell), Paragraph("Infrastructure &amp; Core API", s_cell), Paragraph("____/____/2026", s_cell), Paragraph("<code>[ PENDING ]</code>", s_cell_b)],
        [Paragraph("Partner Secretary", s_cell_b), Paragraph("Secretary Firm Rep", s_cell), Paragraph("Licensed Secretary (MAICSA/MIA)", s_cell), Paragraph("____/____/2026", s_cell), Paragraph("<code>[ PENDING ]</code>", s_cell_b)],
        [Paragraph("Frontend Lead", s_cell_b), Paragraph("Mobile &amp; Web Lead", s_cell), Paragraph("Flutter &amp; React Teams", s_cell), Paragraph("____/____/2026", s_cell), Paragraph("<code>[ PENDING ]</code>", s_cell_b)],
    ]
    sign_t = Table(sign_data, colWidths=[34 * mm, 38 * mm, 50 * mm, 29 * mm, 30 * mm])
    sign_t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, 0), NAVY_PRIMARY),
        ('BOX', (0, 0), (-1, -1), 1, BORDER_COLOR), ('INNERGRID', (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
        ('ROWBACKGROUNDS', (0, 1), (-1, -1), [WHITE, SLATE_BG]),
        ('TOPPADDING', (0, 0), (-1, -1), 4), ('BOTTOMPADDING', (0, 0), (-1, -1), 4),
        ('LEFTPADDING', (0, 0), (-1, -1), 5), ('RIGHTPADDING', (0, 0), (-1, -1), 5),
    ]))
    story.append(sign_t)

    doc.build(story, canvasmaker=NumberedCanvas)
    print(f"[SUCCESS] Compiled v3.0 PDF: {PDF_OUTPUT}")


if __name__ == '__main__':
    build_pdf()
