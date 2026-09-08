/**
 * Cloud Functions for the Glow Beauty Parlor app.
 *
 * Main job: whenever a staff member changes an appointment's status to
 * "confirmed" in Firestore, send an SMS to the customer's phone number
 * telling them their appointment date & time is confirmed.
 *
 * SMS is sent via Twilio (works globally, including Pakistani numbers on a
 * paid/upgraded Twilio account). If you'd rather use a local Pakistani SMS
 * gateway (e.g. Telesign, JazzOTP-style corporate SMS APIs, or a bulk-SMS
 * reseller many parlors use), swap out the body of `sendSms()` below - the
 * rest of the function (the Firestore trigger) stays the same.
 *
 * SETUP:
 *   firebase functions:config:set twilio.sid="ACxxxx" twilio.auth_token="xxxx" twilio.from="+1xxxxxxxxxx"
 *   firebase deploy --only functions
 */

const { onDocumentUpdated } = require("firebase-functions/v2/firestore");
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { setGlobalOptions } = require("firebase-functions/v2");
const admin = require("firebase-admin");
const twilio = require("twilio");
const functions = require("firebase-functions");

admin.initializeApp();
setGlobalOptions({ maxInstances: 10 });

const twilioConfig = functions.config().twilio || {};
const twilioClient =
  twilioConfig.sid && twilioConfig.auth_token
    ? twilio(twilioConfig.sid, twilioConfig.auth_token)
    : null;

/**
 * Converts a Pakistani local number like "03001234567" into E.164 format
 * "+923001234567" that Twilio (and most SMS gateways) require.
 */
function toE164Pakistan(localNumber) {
  const digits = (localNumber || "").replace(/\D/g, "");
  if (digits.startsWith("92")) return `+${digits}`;
  if (digits.startsWith("0")) return `+92${digits.substring(1)}`;
  return `+92${digits}`;
}

async function sendSms(toLocalNumber, message) {
  if (!twilioClient) {
    console.warn(
      "Twilio is not configured (missing functions config twilio.sid/auth_token). " +
        "Skipping SMS send. Message would have been:",
      message
    );
    return;
  }
  const to = toE164Pakistan(toLocalNumber);
  await twilioClient.messages.create({
    body: message,
    from: twilioConfig.from,
    to,
  });
}

function formatDate(timestamp) {
  const date = timestamp.toDate();
  return date.toLocaleDateString("en-GB", {
    weekday: "short",
    day: "2-digit",
    month: "short",
    year: "numeric",
  });
}

/**
 * Fires on every appointment update. Only acts when status just changed
 * TO "confirmed" (so it doesn't re-send if the doc is edited again later).
 */
exports.sendConfirmationSms = onDocumentUpdated(
  "appointments/{appointmentId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    const justConfirmed =
      before.status !== "confirmed" && after.status === "confirmed";

    if (!justConfirmed) return null;
    if (!after.customerPhone) {
      console.warn("Appointment has no customerPhone, cannot send SMS.");
      return null;
    }

    const dateStr = formatDate(after.appointmentDate);
    const message =
      `Glow Beauty Parlor: Hi ${after.customerName}, your appointment is ` +
      `CONFIRMED for ${dateStr} at ${after.appointmentTime}. ` +
      `See you soon!`;

    try {
      await sendSms(after.customerPhone, message);
      console.log(`Confirmation SMS sent to ${after.customerPhone}`);
    } catch (err) {
      console.error("Failed to send confirmation SMS:", err);
    }
    return null;
  }
);

/**
 * Optional: notify admin/staff (via a Firestore "notifications" doc you can
 * show in the staff dashboard, or extend to FCM push) whenever a new
 * appointment request comes in, so staff know to go confirm it.
 */
exports.onNewAppointment = onDocumentCreated(
  "appointments/{appointmentId}",
  async (event) => {
    const appt = event.data.data();
    await admin.firestore().collection("staff_notifications").add({
      title: "New appointment request",
      body: `${appt.customerName} requested ${appt.appointmentTime} on ${formatDate(
        appt.appointmentDate
      )}`,
      appointmentId: event.params.appointmentId,
      read: false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return null;
  }
);
