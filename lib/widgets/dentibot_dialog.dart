import 'package:flutter/material.dart';

class DentiBotDialog extends StatefulWidget {
  const DentiBotDialog({super.key});

  @override
  State<DentiBotDialog> createState() => _DentiBotDialogState();
}

class _DentiBotDialogState extends State<DentiBotDialog> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final List<Map<String, dynamic>> _messages;
  bool _isTyping = false;

  final List<String> _quickQuestions = [
    'How do I book an appointment?',
    'How much does Dental Bracing cost?',
    'How much is Teeth Cleaning?',
    'How much does Teeth Whitening cost?',
    'How much are Dental Implants?',
    'What are the clinic hours?',
    'What should I do for a severe toothache?',
    'What to prepare before Teeth Whitening?',
    'What if I have a penicillin allergy?',
    'What payment methods are accepted?',
    'Can I choose any available dentist?',
    'Where is the clinic located?',
  ];

  @override
  void initState() {
    super.initState();
    final hour = DateTime.now().hour;
    final String greeting = (hour >= 5 && hour < 12)
        ? 'Good morning!'
        : (hour >= 12 && hour < 18)
            ? 'Good afternoon!'
            : 'Good evening!';

    _messages = [
      {
        'sender': 'bot',
        'text':
            '$greeting I am DentiBot, your 24/7 virtual clinic assistant.\n\nI can help you with:\n• 📅 Booking & Rescheduling help\n• 💰 Procedure costs & treatment duration\n• 📋 Pre-procedure preparation rules\n• 🚑 Dental emergency first-aid guidelines\n• 🏥 Clinic hours, doctors & payment options\n\nHow can I help you today?',
      },
    ];
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String query) {
    if (query.trim().isEmpty) return;
    setState(() {
      _messages.add({'sender': 'user', 'text': query.trim()});
      _isTyping = true;
    });
    _messageController.clear();
    _scrollToBottom();

    final String reply = _generateBotResponse(query);

    Future.delayed(const Duration(milliseconds: 450), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({'sender': 'bot', 'text': reply});
        });
        _scrollToBottom();
      }
    });
  }

  String _generateBotResponse(String query) {
    final lower = query.toLowerCase().trim();

    // 1. GREETINGS
    if (RegExp(r'\b(hi|hello|hey|good morning|good afternoon|good evening|kamusta|musta)\b')
        .hasMatch(lower)) {
      final hour = DateTime.now().hour;
      final greeting = (hour >= 5 && hour < 12)
          ? 'Good morning!'
          : (hour >= 12 && hour < 18)
              ? 'Good afternoon!'
              : 'Good evening!';
      return '$greeting Welcome to DentiCare! I am your AI clinic assistant. How can I assist you with your dental consultation, pricing, or appointment booking today?';
    }

    // 2. WHO ARE YOU
    if (lower.contains('who are you') || lower.contains('what can you do')) {
      return 'I am DentiBot, the intelligent clinical assistant for DentiCare. I provide 24/7 clinic information, treatment cost estimates, doctor schedules, pre-procedure health guidance, and emergency dental first-aid triage!';
    }

    // 3. BOOKING PROCEDURE & HOW TO BOOK
    if (lower.contains('how do i book') ||
        lower.contains('how to book') ||
        lower.contains('book appointment') ||
        lower.contains('schedule visit') ||
        lower.contains('make an appointment')) {
      return '📅 Booking with DentiCare is simple via our 4-Step Wizard:\n\n'
          '1️⃣ Select Service: Choose your procedure (Braces, Cleaning, Whitening, Implants).\n'
          '2️⃣ Pick Dentist & Time: Select your doctor, calendar date, and available slot.\n'
          '3️⃣ Patient Details: Enter your name, mobile number, and any drug allergies.\n'
          '4️⃣ Review & Confirm: Tap "Confirm Appointment" to lock your slot atomically!\n\n'
          '👉 You can tap the "Book Now" tab at the bottom of your screen anytime to start!';
    }

    // 4. RESCHEDULING & CANCELLATION
    if (lower.contains('reschedule') ||
        lower.contains('cancel') ||
        lower.contains('change date') ||
        lower.contains('change time')) {
      return '🔄 Rescheduling & Cancellation Policy:\n\n'
          '• To Reschedule: Go to "My Bookings", select your upcoming appointment, tap the blue "Reschedule" button, and pick a new open time slot.\n'
          '• To Cancel: Tap the red "Cancel" button in "My Bookings" and confirm the alert dialog.\n'
          '• Notice: Please reschedule or cancel at least 2 hours before your scheduled time so we can accommodate patients on the waitlist.';
    }

    // 5. PRICING - SPECIFIC PROCEDURES
    if (lower.contains('brac') || lower.contains('orthodontic')) {
      return '🦷 Dental Bracing (Orthodontics):\n\n'
          '• Complete Package: ₱35,000.00 – ₱50,000.00 (Traditional metal & ceramic options).\n'
          '• Monthly Adjustment / Consultation: ₱500.00 – ₱800.00 per visit.\n'
          '• Lead Specialist: Dr. Grace Cabilles (Orthodontics Specialist, 6 yrs experience).\n'
          '• Duration: 1 to 2 hours for bracket placement.\n'
          '• Flexible installment plans are available!';
    }

    if (lower.contains('clean') || lower.contains('prophylaxis')) {
      return '✨ Teeth Cleaning (Oral Prophylaxis):\n\n'
          '• Estimated Cost: ₱600.00 – ₱1,200.00 (depending on tartar/plaque buildup).\n'
          '• Duration: 45 minutes to 1 hour.\n'
          '• Lead Specialist: Dr. Joana Plewa.\n'
          '• Clinical Recommendation: Teeth cleaning is recommended every 6 months to prevent gingivitis and cavities.';
    }

    if (lower.contains('whiten') || lower.contains('bleach')) {
      return '💎 Teeth Whitening (Laser / In-Clinic Bleaching):\n\n'
          '• Estimated Cost: ₱2,000.00 – ₱3,500.00.\n'
          '• Duration: ~1 hour.\n'
          '• Lead Specialist: Dr. Niere Lupmac.\n'
          '• Results: Brightens teeth by 3 to 8 shades in a single in-clinic session!';
    }

    if (lower.contains('implant') || lower.contains('restoration') || lower.contains('crown')) {
      return '🔩 Dental Implants & Restoration:\n\n'
          '• Estimated Cost: ₱15,000.00 – ₱25,000.00 per fixture (titanium post & ceramic crown).\n'
          '• Duration: 1.5 to 3 hours surgical placement.\n'
          '• Lead Specialist: Dr. Ryan Luza (Oral Surgery & Implants, 8 yrs experience).\n'
          '• Provides a permanent, natural-looking replacement for missing teeth.';
    }

    if (lower.contains('extract') || lower.contains('bunot') || lower.contains('wisdom')) {
      return '🦷 Tooth Extraction (Bunot):\n\n'
          '• Simple Extraction: ₱800.00 – ₱1,500.00 per tooth.\n'
          '• Surgical / Impacted Wisdom Tooth (Odontectomy): ₱3,500.00 – ₱7,000.00.\n'
          '• Procedure includes local anesthesia and post-op wound care instructions.';
    }

    if (lower.contains('pasta') || lower.contains('filling') || lower.contains('cavity')) {
      return '🦷 Dental Fillings (Pasta):\n\n'
          '• Light-Cure Composite (Tooth-colored): ₱700.00 – ₱1,200.00 per surface.\n'
          '• Duration: 30 to 45 minutes.\n'
          '• Seamlessly matches your natural tooth shade!';
    }

    if (lower.contains('root canal') || lower.contains('endodontic')) {
      return '🦷 Root Canal Therapy:\n\n'
          '• Estimated Cost: ₱5,000.00 – ₱8,000.00 per canal.\n'
          '• Lead Specialist: Dr. Ryan Luza (Endodontics Specialist).\n'
          '• Saves severely infected or decayed teeth without extraction.';
    }

    if (lower.contains('cost') || lower.contains('price') || lower.contains('fee') || lower.contains('how much')) {
      return '💰 Summary of Treatment Pricing at DentiCare:\n\n'
          '• Teeth Cleaning: ₱600.00 – ₱1,200.00\n'
          '• Teeth Whitening: ₱2,000.00 – ₱3,500.00\n'
          '• Dental Fillings (Pasta): ₱700.00 – ₱1,200.00\n'
          '• Tooth Extraction: ₱800.00 – ₱1,500.00\n'
          '• Dental Bracing: ₱35,000.00 – ₱50,000.00 (Adjustments: ₱500–₱800)\n'
          '• Dental Implants: ₱15,000.00 – ₱25,000.00\n\n'
          'Ask me about any specific procedure for complete details!';
    }

    // 6. PRE-PROCEDURE PREPARATION GUIDANCE
    if (lower.contains('prepare') || lower.contains('preparation') || lower.contains('before')) {
      if (lower.contains('whiten')) {
        return '📋 Preparation for Teeth Whitening:\n\n'
            '1. Avoid dark-colored foods and beverages (coffee, dark tea, cola, soy sauce) 24 hours prior.\n'
            '2. Brush your teeth thoroughly before arriving at the clinic.\n'
            '3. If you have sensitive teeth, inform your dentist so a desensitizing agent can be applied.';
      } else if (lower.contains('extract') || lower.contains('surgery')) {
        return '📋 Preparation for Tooth Extraction / Surgery:\n\n'
            '1. Eat a light meal 1 to 2 hours before the procedure.\n'
            '2. Avoid taking Aspirin or blood-thinning medications unless approved by your doctor.\n'
            '3. Disclose all medical conditions (hypertension, diabetes) and drug allergies in Step 3.\n'
            '4. Arrange for someone to accompany you if having complex wisdom tooth surgery.';
      } else if (lower.contains('brac')) {
        return '📋 Preparation for Dental Bracing:\n\n'
            '1. Have your routine dental cleaning done prior to bracket installation.\n'
            '2. Eat a hearty meal before your session, as teeth may feel tender for 2–3 days following installation.\n'
            '3. Prepare soft foods (soups, porridge, yogurt) for your first few days with braces.';
      }
      return '📋 Pre-Appointment Guidelines:\n\n'
          '• Please arrive 10 minutes before your scheduled appointment.\n'
          '• Brush and floss your teeth before your consultation.\n'
          '• Ensure you have your medical history and list of allergies ready to disclose.';
    }

    // 7. DENTAL EMERGENCIES & FIRST AID
    if (lower.contains('emergency') ||
        lower.contains('toothache') ||
        lower.contains('masakit') ||
        lower.contains('pain') ||
        lower.contains('knocked') ||
        lower.contains('bleeding') ||
        lower.contains('broken tooth')) {
      if (lower.contains('knocked')) {
        return '🚨 Emergency: Knocked-Out (Avulsed) Tooth!\n\n'
            '1. Pick up tooth by the crown only (NEVER touch the root!).\n'
            '2. Do NOT scrub or disinfect the tooth.\n'
            '3. Place the tooth in a clean container with cold milk or saliva.\n'
            '4. Visit DentiCare immediately within 30 to 60 minutes for the best chance of saving the tooth!';
      }
      if (lower.contains('bleed')) {
        return '🚨 Emergency: Bleeding Gums or Trauma:\n\n'
            '1. Apply firm, steady pressure with clean sterile gauze for 15–20 minutes.\n'
            '2. Apply a cold compress to the outside of the cheek.\n'
            '3. If bleeding does not stop after 30 minutes, visit our clinic or the nearest emergency room.';
      }
      return '🚨 Severe Toothache Relief & First Aid:\n\n'
          '1. Rinse mouth gently with warm salt water (1/2 tsp salt in 1 cup warm water).\n'
          '2. Use dental floss to gently remove any food caught between teeth.\n'
          '3. Apply a cold compress to the outside of your cheek (15 mins on / 15 mins off).\n'
          '4. Take Paracetamol or Ibuprofen if not allergic.\n'
          '⚠️ CAUTION: Never place crushed aspirin directly against gums—it causes severe tissue burns!\n'
          '👉 Please book an urgent checkup right away.';
    }

    // 8. ALLERGIES & CLINICAL SAFETY (PENICILLIN)
    if (lower.contains('allergy') || lower.contains('allergies') || lower.contains('penicillin') || lower.contains('amoxicillin')) {
      return '⚠️ Clinical Safety & Drug Allergies:\n\n'
          '• DentiCare takes patient safety seriously! When booking your appointment in Step 3, make sure to enter your drug allergies (e.g., Penicillin, Amoxicillin, Sulfa, Latex).\n'
          '• Your allergy will trigger a prominent visual warning banner on the clinic Reception Chair Board.\n'
          '• Our dentists will automatically prescribe safe alternative antibiotics (such as Clindamycin or Erythromycin).';
    }

    // 9. CLINIC HOURS & SCHEDULE
    if (lower.contains('hour') || lower.contains('schedule') || lower.contains('open') || lower.contains('close') || lower.contains('operating')) {
      return '⏰ DentiCare Operating Hours:\n\n'
          '• Monday to Saturday: 8:00 AM – 7:00 PM (Philippine Standard Time)\n'
          '• Sunday: Closed for clinic deep sterilization & maintenance.\n'
          '• Lunch break rotation ensures continuous chair coverage from 12:00 PM to 1:00 PM.';
    }

    // 10. LOCATION & CONTACT HOTLINE
    if (lower.contains('location') || lower.contains('where') || lower.contains('address') || lower.contains('contact') || lower.contains('phone') || lower.contains('hotline')) {
      return '📍 Clinic Location & Contact Details:\n\n'
          '• Address: 123 Healthcare Blvd., Matina, Davao City, Philippines (Near UM Campus)\n'
          '• Front Desk Telephone: (082) 297-7000\n'
          '• Mobile Hotline: 0987-654-3210\n'
          '• Official Email: support@denticare.ph';
    }

    // 11. PAYMENT METHODS, DISCOUNTS & INSURANCE
    if (lower.contains('payment') ||
        lower.contains('pay') ||
        lower.contains('gcash') ||
        lower.contains('maya') ||
        lower.contains('card') ||
        lower.contains('cash') ||
        lower.contains('hmo') ||
        lower.contains('philhealth') ||
        lower.contains('discount') ||
        lower.contains('senior') ||
        lower.contains('pwd')) {
      return '💳 Payment Options & Discounts:\n\n'
          '• Payment Channels: Cash, GCash, Maya, Debit Cards, and Visa/Mastercard Credit Cards.\n'
          '• Senior Citizen & PWD: We honor the 20% statutory discount on consultation and basic procedures upon presentation of a valid government ID.\n'
          '• Installment Options: Available for Orthodontic Dental Bracing (downpayment + monthly adjustment fees).\n'
          '• HMO / Insurance: We accept major accredited healthcare cards. Please present your HMO card at the reception desk during check-in.';
    }

    // 12. DENTISTS & DOCTORS
    if (lower.contains('dentist') || lower.contains('doctor') || lower.contains('specialist') || lower.contains('who')) {
      return '👨‍⚕️ Licensed Dental Specialists at DentiCare:\n\n'
          '1. Dr. Grace Cabilles – Orthodontics & Aesthetic Dentistry (6 yrs exp)\n'
          '2. Dr. Joana Plewa – Pediatric Dentistry & Preventive Prophylaxis (7 yrs exp)\n'
          '3. Dr. Ryan Luza – Oral Surgery, Implants & Endodontics (8 yrs exp)\n'
          '4. Dr. Niere Lupmac – Periodontics & Gum Disease Therapy (5 yrs exp)\n'
          '5. "Any Available Dentist" – Select this option in Step 2 for the quickest available queue slot!';
    }

    // 13. CHILDREN / PEDIATRIC DENTISTRY
    if (lower.contains('kid') || lower.contains('child') || lower.contains('baby') || lower.contains('pediatric')) {
      return '👶 Pediatric Dental Care:\n\n'
          'Yes, we cater to children and toddlers! Dr. Joana Plewa specializes in gentle pediatric dentistry, fluoride treatments, pit and fissure sealants, and cavity prevention in a warm, child-friendly environment.';
    }

    // 14. DEFAULT SMART FALLBACK
    return 'Thank you for reaching out! I can assist you with:\n\n'
        '• "How much does [Service] cost?" (Bracing, Cleaning, Whitening, Implants)\n'
        '• "What are the clinic hours?"\n'
        '• "How do I book an appointment?"\n'
        '• "What to prepare before Teeth Whitening?"\n'
        '• "What should I do for a severe toothache?"\n'
        '• "Where is the clinic located?"\n\n'
        'Feel free to type your question or tap one of the suggested categories below!';
  }

  void _resetChat() {
    final hour = DateTime.now().hour;
    final String greeting = (hour >= 5 && hour < 12)
        ? 'Good morning!'
        : (hour >= 12 && hour < 18)
            ? 'Good afternoon!'
            : 'Good evening!';

    setState(() {
      _messages.clear();
      _messages.add({
        'sender': 'bot',
        'text':
            '$greeting I am DentiBot, your virtual clinic assistant. How can I assist you with your appointment today?',
        'quickChips': [
          'How do I book an appointment?',
          'How much does Dental Bracing cost?',
          'What are the clinic hours?',
        ],
      });
      _isTyping = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 660),
        child: Column(
          children: [
            // Bot Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFF003B81),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(22),
                  topRight: Radius.circular(22),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      color: Color(0xFF003B81),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'DentiBot Assistant',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: const BoxDecoration(
                                color: Color(0xFF10B981),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10)),
                              ),
                              child: const Text(
                                '24/7 AI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'Online • Answers FAQs, Pricing & Emergency triage',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Restart Consultation',
                    icon: const Icon(Icons.refresh_rounded,
                        color: Colors.white70, size: 20),
                    onPressed: _resetChat,
                  ),
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),

            // Message History
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length + (_isTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _messages.length && _isTyping) {
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF334155)
                              : const Color(0xFFEBF3FC),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF003B81),
                              ),
                            ),
                            SizedBox(width: 8),
                            Text(
                              'DentiBot is typing...',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontStyle: FontStyle.italic,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final msg = _messages[index];
                  final isBot = msg['sender'] == 'bot';
                  final String text = msg['text'] ?? '';

                  return Align(
                    alignment: isBot
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      constraints: const BoxConstraints(maxWidth: 360),
                      decoration: BoxDecoration(
                        color: isBot
                            ? (isDark
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFEBF3FC))
                            : const Color(0xFF003B81),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(16),
                          topRight: const Radius.circular(16),
                          bottomLeft: Radius.circular(isBot ? 4 : 16),
                          bottomRight: Radius.circular(isBot ? 16 : 4),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Text(
                        text,
                        style: TextStyle(
                          color: isBot
                              ? (isDark ? Colors.white : const Color(0xFF0F172A))
                              : Colors.white,
                          fontSize: 12.5,
                          height: 1.42,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quick Questions Horizontal Scrollable Bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0B132B) : const Color(0xFFF8FAFC),
                border: Border(
                  top: BorderSide(
                    color: isDark ? Colors.white10 : Colors.black12,
                    width: 0.5,
                  ),
                ),
              ),
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: _quickQuestions.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final q = _quickQuestions[i];
                    return ActionChip(
                      label: Text(
                        q,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white : const Color(0xFF003B81),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onPressed: () => _sendMessage(q),
                      backgroundColor: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFEBF3FC),
                      side: BorderSide(
                        color: isDark
                            ? Colors.white24
                            : const Color(0xFF003B81).withValues(alpha: 0.2),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Input Row
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ask DentiBot about prices, prep, booking...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF1F5F9),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: Color(0xFF003B81),
                        ),
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFF003B81),
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded,
                          color: Colors.white, size: 18),
                      onPressed: () => _sendMessage(_messageController.text),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
