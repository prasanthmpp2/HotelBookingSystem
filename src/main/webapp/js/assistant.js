document.addEventListener('DOMContentLoaded', function () {
    function createAssistant() {
        const container = document.createElement('div');
        container.className = 'aurelia-assistant';

        const panel = document.createElement('div');
        panel.className = 'aurelia-panel';
        panel.style.display = 'none';

        panel.innerHTML = `
            <div class="header">
                <div style="display:flex; align-items:center; gap:10px;">
                    <div style="width:10px; height:10px; border-radius:50%; background:#10B981; box-shadow:0 0 8px #10B981;"></div>
                    <div>
                        <div style="font-size:0.95rem; font-weight:700;">Aurelia Concierge</div>
                        <div style="font-size:0.7rem; color:#94A3B8; font-weight:400;">Virtual Luxury Assistant</div>
                    </div>
                </div>
                <button type="button" id="closeAurelia" style="background:none; border:none; color:white; font-size:1.2rem; cursor:pointer;">&times;</button>
            </div>
            <div class="content">
                <p style="font-size:0.82rem; color:#64748B; margin-bottom:12px;">
                    Good day! How may I assist your Grand Aurelia stay today? Select a topic or type below:
                </p>
                <ul class="aurelia-faq"></ul>
                <div class="aurelia-answer" style="display:none;"></div>
                
                <div style="margin-top:14px; display:flex; gap:6px;">
                    <input type="text" id="aureliaInput" placeholder="Ask Aurelia anything..." style="flex:1; padding:8px 12px; border-radius:6px; border:1px solid #CBD5E1; font-size:0.85rem; outline:none;">
                    <button type="button" id="aureliaSend" class="gold-button" style="padding:8px 14px; font-size:0.75rem;">Ask</button>
                </div>
            </div>
        `;

        const btn = document.createElement('div');
        btn.className = 'aurelia-button';
        btn.setAttribute('title', 'Chat with Aurelia Concierge');
        btn.innerHTML = '✦';

        container.appendChild(panel);
        container.appendChild(btn);
        document.body.appendChild(container);

        const faqList = panel.querySelector('.aurelia-faq');
        const answerEl = panel.querySelector('.aurelia-answer');
        const inputEl = panel.querySelector('#aureliaInput');
        const sendBtn = panel.querySelector('#aureliaSend');
        const closeBtn = panel.querySelector('#closeAurelia');

        const faqs = [
            {
                q: '🕒 What are the Check-in & Check-out hours?',
                a: 'Check-in commences from 14:00 (2:00 PM). Check-out is until 12:00 noon. Complimentary luggage sanctuary and early access are granted subject to availability.'
            },
            {
                q: '🎟️ Are there any active privilege discount coupons?',
                a: 'Yes! Use code "WELCOME10" for 10% off your reservation, or "AURELIA25" for 25% off luxury suites on checkout.'
            },
            {
                q: '🥐 Is gourmet breakfast included?',
                a: 'All our Suites and Villas include complimentary artisanal multi-course breakfast at L\'Aurelia or served in your private balcony cabana.'
            },
            {
                q: '🚘 Do you provide airport limousine transfers?',
                a: 'Complimentary private Rolls-Royce or Mercedes S-Class airport transfer is provided for Presidential Penthouse and Royal Villa guests.'
            },
            {
                q: '🛡️ What is the cancellation policy?',
                a: 'Flexible cancellation is offered up to 48 hours before check-in through your Guest Dashboard.'
            }
        ];

        function showAnswer(text) {
            answerEl.style.display = 'block';
            answerEl.innerHTML = '<span style="color:#C5A059; font-weight:700;">Aurelia: </span>' + text;
            answerEl.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        }

        faqs.forEach(function (item) {
            const li = document.createElement('li');
            li.textContent = item.q;
            li.addEventListener('click', function () {
                showAnswer(item.a);
            });
            faqList.appendChild(li);
        });

        function handleQuery() {
            const text = inputEl.value.trim().toLowerCase();
            if (!text) return;
            inputEl.value = '';

            if (text.includes('checkin') || text.includes('check-in') || text.includes('time') || text.includes('hours')) {
                showAnswer('Check-in is at 2:00 PM and check-out is at 12:00 PM noon. Our concierge desk is open 24/7 for late arrivals.');
            } else if (text.includes('coupon') || text.includes('code') || text.includes('discount') || text.includes('promo')) {
                showAnswer('Use promo code WELCOME10 for 10% off, or AURELIA25 for 25% off our premium suites.');
            } else if (text.includes('breakfast') || text.includes('food') || text.includes('dining') || text.includes('eat')) {
                showAnswer('Our signature restaurant L\'Aurelia offers 24-hour in-suite dining and multi-course organic breakfast daily.');
            } else if (text.includes('cancel') || text.includes('refund')) {
                showAnswer('You may cancel any confirmed reservation directly from your Guest Dashboard under "My Bookings".');
            } else if (text.includes('wifi') || text.includes('internet')) {
                showAnswer('Complimentary 1 Gbps ultra-high-speed Wi-Fi is accessible in all suites and across hotel grounds.');
            } else if (text.includes('pool') || text.includes('spa')) {
                showAnswer('Our heated sunset infinity pool and Lotus Thermal Spa are open daily from 6:00 AM to 10:00 PM.');
            } else {
                showAnswer('Thank you for your inquiry regarding "' + text + '". Our 24/7 concierge team is standing by. You may also contact us directly at concierge@grandaurelia.com.');
            }
        }

        sendBtn.addEventListener('click', handleQuery);
        inputEl.addEventListener('keypress', function (e) {
            if (e.key === 'Enter') handleQuery();
        });

        btn.addEventListener('click', function () {
            panel.style.display = panel.style.display === 'none' ? 'block' : 'none';
        });

        closeBtn.addEventListener('click', function () {
            panel.style.display = 'none';
        });
    }

    createAssistant();
});
