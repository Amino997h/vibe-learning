// إدارة التنقل خطوة بخطوة (Question by Question / Duolingo Style)
let currentStep = 1;
const totalSteps = 8;
let stateAnswered = false;

// تحديث شريط التقدم والعداد العلوي
function updateProgress() {
  const fill = document.getElementById("progress-fill");
  const counter = document.getElementById("question-counter");
  if (fill) {
    const percent = ((currentStep - 1) / totalSteps) * 100;
    fill.style.width = Math.max(percent, 10) + "%";
  }
  if (counter) {
    counter.textContent = currentStep + " / " + totalSteps;
  }
}

// عرض بطاقة الخطوة الحالية وإخفاء الباقي
function showStep(stepNumber) {
  document.querySelectorAll(".step-card").forEach(card => card.classList.remove("active"));
  const targetCard = document.getElementById("step-" + stepNumber);
  if (targetCard) {
    targetCard.classList.add("active");
  }
  hideFeedback();
  updateProgress();
}

// إظهار صندوق النتيجة أسفل الشاشة
function showFeedback(isCorrect, answerText, explanation) {
  stateAnswered = true;
  const bar = document.getElementById("bottom-bar");
  const content = document.getElementById("feedback-content");
  const title = document.getElementById("feedback-title");
  const desc = document.getElementById("feedback-desc");
  const btn = document.getElementById("main-action-btn");

  bar.className = "bottom-bar " + (isCorrect ? "correct" : "incorrect");
  content.style.display = "flex";

  if (isCorrect) {
    title.textContent = "ممتاز! أحسنت ✔️";
    desc.textContent = explanation || "";
    btn.textContent = "متابعة";
    btn.className = "action-btn";
  } else {
    title.textContent = "إجابة غير صحيحة ❌";
    let detail = "";
    if (answerText) {
      detail += "الحل الصحيح: " + answerText + "\n";
    }
    if (explanation) {
      detail += "💡 الشرح: " + explanation;
    }
    desc.innerText = detail;
    btn.textContent = "متابعة";
    btn.className = "action-btn btn-error";
  }
}

function hideFeedback() {
  stateAnswered = false;
  const bar = document.getElementById("bottom-bar");
  const content = document.getElementById("feedback-content");
  const btn = document.getElementById("main-action-btn");

  if (bar) bar.className = "bottom-bar";
  if (content) content.style.display = "none";
  if (btn) {
    btn.textContent = "تحقق";
    btn.className = "action-btn";
  }
}

// الضغط على الزر الرئيسي أسفل الشاشة
function handleMainAction() {
  if (stateAnswered) {
    // الانتقال للسؤال التالي
    if (currentStep < totalSteps) {
      currentStep++;
      showStep(currentStep);
    } else {
      // إنهاء الدرس
      showFinishScreen();
    }
  } else {
    // إذا كان تمرين إدخال نص ولم يتم التحقق بعد
    if (currentStep === 7) {
      const input = document.getElementById("type-input");
      if (input) {
        const expected = window.ex7Answer || "";
        const expl = window.ex7Expl || "";
        const val = input.value.trim().toLowerCase();
        const isOk = (val === String(expected).trim().toLowerCase());
        showFeedback(isOk, expected, expl);
      }
    } else {
      // تنبيه باختيار إجابة
      alert("يرجى اختيار أو حل السؤال أولاً للمتابعة!");
    }
  }
}

function showFinishScreen() {
  document.querySelectorAll(".step-card").forEach(c => c.style.display = "none");
  const topNav = document.querySelector(".top-nav");
  const bottomBar = document.getElementById("bottom-bar");
  if (topNav) topNav.style.display = "none";
  if (bottomBar) bottomBar.style.display = "none";

  const finish = document.getElementById("finish-screen");
  if (finish) {
    finish.style.display = "flex";
  }
}

// 1, 2, 3, 4, 6: التحقق من الخيارات والأسطر
function checkOption(btn, isCorrect, answer, expl) {
  if (stateAnswered) return;
  // إزالة التحديد السابق
  btn.parentElement.querySelectorAll("button").forEach(b => b.classList.remove("selected"));
  btn.classList.add("selected");
  showFeedback(isCorrect, answer, expl);
}

// 5: تمرين ترتيب الكتل (Scramble)
let chosenIndices = [];

function selectScrambleBlock(btn, index) {
  if (stateAnswered) return;
  const blocks = window.scrambleBlocks || [];
  chosenIndices.push(index);
  btn.style.display = "none";

  const display = document.getElementById("scramble-display");
  if (display) {
    display.textContent = chosenIndices.map(i => blocks[i]).join("\n");
  }

  const expected = window.correctOrder || [];
  if (chosenIndices.length === blocks.length) {
    const chosenTexts = chosenIndices.map(i => blocks[i].trim());
    const expectedTexts = expected.map(s => String(s).trim());
    const isCorrect = (JSON.stringify(chosenTexts) === JSON.stringify(expectedTexts));
    const correctFormatted = expectedTexts.join("  ←  ");
    showFeedback(isCorrect, correctFormatted, window.scrambleExplanation || "الترتيب المنطقي لعمليات البرنامج.");
  }
}

function resetCurrentScramble() {
  if (stateAnswered) return;
  chosenIndices = [];
  const display = document.getElementById("scramble-display");
  if (display) display.textContent = "";
  document.querySelectorAll("#scramble-btns button").forEach(b => b.style.display = "inline-block");
}

// 8: تمرين مطابقة الأزواج (Speed Match)
let currentSelectedLeft = null;
let currentMatchedCount = 0;

function selectLeftPair(btn, key) {
  if (stateAnswered) return;
  document.querySelectorAll(".match-side:first-child .match-card").forEach(b => b.classList.remove("active-match"));
  btn.classList.add("active-match");
  currentSelectedLeft = { btn, key: String(key).trim() };
}

function selectRightPair(btn, val) {
  if (stateAnswered || !currentSelectedLeft) return;

  const pairs = window.matchPairs || {};
  const currentKey = currentSelectedLeft.key;
  const expectedVal = String(pairs[currentKey] || "").trim();
  const clickedVal = String(val).trim();

  const cleanExpected = expectedVal.replace(/^["]|["]$/g, "");
  const cleanClicked = clickedVal.replace(/^["]|["]$/g, "");

  if (expectedVal === clickedVal || cleanExpected === cleanClicked) {
    currentSelectedLeft.btn.style.visibility = "hidden";
    btn.style.visibility = "hidden";
    currentSelectedLeft = null;
    currentMatchedCount++;

    const totalPairs = Object.keys(pairs).length;
    if (currentMatchedCount >= totalPairs) {
      showFeedback(true, "جميع الأزواج متطابقة!", window.matchExplanation || "أحسنت الربط بين كل مفاهيم C ووظائفها!");
    }
  } else {
    currentSelectedLeft.btn.classList.remove("active-match");
    currentSelectedLeft = null;
  }
}

// تفعيل العرض الأولي عند تحميل الصفحة
document.addEventListener("DOMContentLoaded", () => {
  showStep(1);
});
