(function () {
    var form = document.getElementById('examForm');
    if (!form) return;

    var remaining = parseInt(form.dataset.remaining, 10) || 0;
    var total = parseInt(form.dataset.total, 10) || 0;
    var storeKey = form.dataset.key;
    var deadline = Date.now() + remaining * 1000;   // based on the clock, so a background tab does not drift

    var timerBox = document.getElementById('timerBox');
    var timerEl = document.getElementById('timer');
    var statusEl = document.getElementById('timerStatus');
    var answeredEl = document.getElementById('answeredCount');
    var fill = document.getElementById('progressFill');
    var confirmDialog = document.getElementById('confirmDialog');
    var confirmText = document.getElementById('confirmText');
    var timeUpDialog = document.getElementById('timeUpDialog');
    var submitting = false;

    /* ---------- answers: progress, navigator, saved copy ---------- */
    function readAnswers() {
        var out = {};
        form.querySelectorAll('input[type=radio]:checked').forEach(function (r) {
            var m = /answers\[(\d+)\]/.exec(r.name);
            if (m) out[m[1]] = r.value;
        });
        return out;
    }

    function refresh() {
        var answers = readAnswers();
        var count = Object.keys(answers).length;
        answeredEl.textContent = count;
        fill.style.width = (total ? (count / total) * 100 : 0) + '%';

        form.querySelectorAll('.question').forEach(function (q) {
            q.classList.toggle('answered', answers.hasOwnProperty(q.dataset.qid));
        });
        form.querySelectorAll('.nav-grid .nav-dot').forEach(function (d) {
            d.classList.toggle('on', answers.hasOwnProperty(d.dataset.qid));
        });
        try { sessionStorage.setItem(storeKey, JSON.stringify(answers)); } catch (e) { }
        return count;
    }

    // restore after a refresh
    try {
        var saved = JSON.parse(sessionStorage.getItem(storeKey) || '{}');
        Object.keys(saved).forEach(function (qid) {
            var r = form.querySelector('input[name="answers[' + qid + ']"][value="' + saved[qid] + '"]');
            if (r) r.checked = true;
        });
    } catch (e) { }

    form.addEventListener('change', refresh);
    refresh();

    /* ---------- submit with a confirmation ---------- */
    function openConfirm() {
        var count = refresh();
        var left = total - count;
        confirmText.textContent = left === 0
            ? 'You answered all ' + total + ' questions. You cannot change them after this.'
            : left + (left === 1 ? ' question is' : ' questions are') + ' still blank and will count as wrong. You cannot change your answers after this.';
        if (typeof confirmDialog.showModal === 'function') confirmDialog.showModal();
        else if (window.confirm(confirmText.textContent)) doSubmit();
    }

    function doSubmit() {
        if (submitting) return;
        submitting = true;
        try { sessionStorage.removeItem(storeKey); } catch (e) { }
        form.querySelectorAll('button').forEach(function (b) { b.disabled = true; });
        form.submit();   // form.submit() does not fire the submit event, so there is no loop
    }

    form.addEventListener('submit', function (e) { e.preventDefault(); openConfirm(); });
    document.getElementById('submitBtnSide').addEventListener('click', openConfirm);
    document.getElementById('keepWorking').addEventListener('click', function () { confirmDialog.close(); });
    document.getElementById('confirmSubmit').addEventListener('click', function () { confirmDialog.close(); doSubmit(); });

    window.addEventListener('beforeunload', function (e) {
        if (submitting) return;
        if (Object.keys(readAnswers()).length) { e.preventDefault(); e.returnValue = ''; }
    });

    /* ---------- timer ---------- */
    function fmt(s) {
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), sec = s % 60;
        var mm = (h && m < 10 ? '0' : '') + m, ss = (sec < 10 ? '0' : '') + sec;
        return (h ? h + ':' : '') + mm + ':' + ss;
    }

    var said5 = false, said1 = false;
    function tick() {
        var left = Math.max(0, Math.round((deadline - Date.now()) / 1000));
        timerEl.textContent = fmt(left);
        timerBox.classList.toggle('warn', left <= 300 && left > 60);
        timerBox.classList.toggle('urgent', left <= 60);

        if (left <= 300 && !said5) { said5 = true; if (left > 60) statusEl.textContent = '5 minutes left.'; }
        if (left <= 60 && !said1) { said1 = true; statusEl.textContent = '1 minute left.'; }

        if (left === 0 && !submitting) {
            clearInterval(handle);
            if (confirmDialog.open) confirmDialog.close();
            if (typeof timeUpDialog.showModal === 'function') {
                timeUpDialog.addEventListener('cancel', function (ev) { ev.preventDefault(); });
                timeUpDialog.showModal();
            }
            doSubmit();
        }
    }
    var handle = setInterval(tick, 250);
    tick();
})();
