import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../models/company_workspace_model.dart';
import '../../../services/company_workspace_service.dart';

class CompanySoaTab extends StatefulWidget {
  final String companyName;

  const CompanySoaTab({super.key, required this.companyName});

  @override
  State<CompanySoaTab> createState() => _CompanySoaTabState();
}

class _CompanySoaTabState extends State<CompanySoaTab> {
  final TextEditingController _pinController = TextEditingController();
  String? _pinError;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _unlockWithPin() {
    final ok = CompanyWorkspaceService.instance.verifyPin(_pinController.text);
    if (!ok) {
      setState(() => _pinError = 'Incorrect PIN. Please try again.');
    } else {
      _pinController.clear();
      setState(() => _pinError = null);
    }
  }

  void _showAddTransactionDialog(BuildContext context, SoaEntryType initialType) {
    final descCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final receiptNoCtrl = TextEditingController(
      text: 'RESIT-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch % 1000}',
    );
    final receiptFileCtrl = TextEditingController();
    var entryType = initialType;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text(
                entryType == SoaEntryType.credit
                    ? 'Add Credit (+ Payment / Deposit)'
                    : 'Deduct Debit (- Fee / Disbursement)',
                style: GoogleFonts.poppins(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedButton<SoaEntryType>(
                        segments: const [
                          ButtonSegment(
                            value: SoaEntryType.credit,
                            label: Text('+ Add (Credit)'),
                          ),
                          ButtonSegment(
                            value: SoaEntryType.debit,
                            label: Text('- Minus (Debit)'),
                          ),
                        ],
                        selected: {entryType},
                        onSelectionChanged: (sel) {
                          setDialogState(() => entryType = sel.first);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Description (e.g. SSM Lodgement / Retainer)',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: amountCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Amount (RM)',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: receiptNoCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Receipt / Resit No.',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: receiptFileCtrl,
                        style: GoogleFonts.poppins(fontSize: 12.5),
                        decoration: InputDecoration(
                          labelText: 'Receipt File Name (optional)',
                          hintText: 'e.g. Resit_SSM_102.pdf',
                          labelStyle: GoogleFonts.poppins(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogCtx),
                  child: Text('Cancel', style: GoogleFonts.poppins(fontSize: 12)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final parsed = double.tryParse(amountCtrl.text.trim());
                    if (descCtrl.text.trim().isEmpty || parsed == null || parsed <= 0) {
                      return;
                    }
                    CompanyWorkspaceService.instance.addSoaTransaction(
                      companyName: widget.companyName,
                      description: descCtrl.text.trim(),
                      type: entryType,
                      amount: parsed,
                      receiptNo: receiptNoCtrl.text.trim().isEmpty
                          ? 'RESIT-${DateTime.now().millisecondsSinceEpoch % 1000}'
                          : receiptNoCtrl.text.trim(),
                      receiptFileName: receiptFileCtrl.text.trim().isEmpty
                          ? null
                          : receiptFileCtrl.text.trim(),
                    );
                    Navigator.pop(dialogCtx);
                  },
                  child: Text('Record Entry', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showReceiptDialog(BuildContext context, SoaTransaction txn) {
    final isCredit = txn.type == SoaEntryType.credit;
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              const Icon(Icons.receipt_long_rounded, color: Color(0xFF062AAE)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Official Receipt (Resit)',
                  style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _receiptRow('Company', txn.companyName),
                _receiptRow('Receipt No.', txn.receiptNo),
                _receiptRow('Date', DateFormat('dd MMM yyyy, hh:mm a').format(txn.date)),
                _receiptRow('Description', txn.description),
                _receiptRow(
                  'Type',
                  isCredit ? 'Credit (+ Add)' : 'Debit (- Deduct)',
                ),
                _receiptRow(
                  'Amount',
                  '${isCredit ? '+' : '-'} RM ${txn.amount.toStringAsFixed(2)}',
                ),
                _receiptRow('Recorded By', txn.recordedBy),
                if (txn.receiptFileName != null)
                  _receiptRow('Stored File', txn.receiptFileName!),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text('Close', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF64748B)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = CompanyWorkspaceService.instance;
    return AnimatedBuilder(
      animation: service,
      builder: (context, _) {
        if (!service.isPinUnlocked) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEFF6FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.lock_outline_rounded, color: Color(0xFF062AAE), size: 26),
                ),
                const SizedBox(height: 12),
                Text(
                  'Secretary PIN Account Required',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Enter your Secretary PIN to view Statement of Account (SOA), live balance, and receipts (Resit).',
                  style: GoogleFonts.poppins(fontSize: 11.5, color: const Color(0xFF64748B)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: 220,
                  child: TextField(
                    controller: _pinController,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    onSubmitted: (_) => _unlockWithPin(),
                    style: GoogleFonts.poppins(fontSize: 15, letterSpacing: 6, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: 'PIN (Demo: 1234)',
                      hintStyle: GoogleFonts.poppins(fontSize: 11.5, letterSpacing: 0, color: const Color(0xFF94A3B8)),
                      errorText: _pinError,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _unlockWithPin,
                  icon: const Icon(Icons.lock_open_rounded, size: 16),
                  label: Text(
                    'Unlock SOA & Receipts',
                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF062AAE),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          );
        }

        final balance = service.getSoaBalance(widget.companyName);
        final txns = service.getSoaForCompany(widget.companyName);
        final isPositive = balance >= 0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF062AAE), Color(0xFF1E40AF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SOA Account Balance',
                        style: GoogleFonts.poppins(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: service.lockPin,
                        icon: const Icon(Icons.lock_outline_rounded, size: 14, color: Colors.white),
                        label: Text(
                          'Lock PIN',
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.white),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${isPositive ? '' : '-'}RM ${balance.abs().toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _showAddTransactionDialog(context, SoaEntryType.credit),
                          icon: const Icon(Icons.add_rounded, size: 16),
                          label: Text('Add (+)', style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF062AAE),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showAddTransactionDialog(context, SoaEntryType.debit),
                          icon: const Icon(Icons.remove_rounded, size: 16, color: Colors.white),
                          label: Text(
                            'Minus (-)',
                            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Statement & Receipts (Resit)',
              style: GoogleFonts.poppins(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 10),
            if (txns.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  'No SOA transactions recorded for this company yet.',
                  style: GoogleFonts.poppins(fontSize: 12, color: const Color(0xFF64748B)),
                  textAlign: TextAlign.center,
                ),
              )
            else
              for (final txn in txns)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: txn.type == SoaEntryType.credit
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          txn.type == SoaEntryType.credit
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          size: 18,
                          color: txn.type == SoaEntryType.credit
                              ? const Color(0xFF059669)
                              : const Color(0xFFDC2626),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              txn.description,
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            Text(
                              '${DateFormat('dd MMM yyyy').format(txn.date)} • ${txn.receiptNo}',
                              style: GoogleFonts.poppins(fontSize: 10.5, color: const Color(0xFF64748B)),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${txn.type == SoaEntryType.credit ? '+' : '-'} RM ${txn.amount.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: txn.type == SoaEntryType.credit
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFDC2626),
                            ),
                          ),
                          const SizedBox(height: 2),
                          InkWell(
                            onTap: () => _showReceiptDialog(context, txn),
                            child: Text(
                              'View Resit',
                              style: GoogleFonts.poppins(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF062AAE),
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
          ],
        );
      },
    );
  }
}
