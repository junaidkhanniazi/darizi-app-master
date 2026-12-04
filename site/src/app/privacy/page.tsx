import { pageMeta } from '../../data/meta';
import LegalPage, { Contact } from '../../components/LegalPage';
import { PAGES, MAKER } from '../../data/site';

export const metadata = pageMeta(PAGES.privacy);

// Every statement here must match what the app actually does (lib/ in this repo).
export default function Privacy() {
  return (
    <LegalPage page={PAGES.privacy} heading="Privacy policy" dated>
      <p>Assan Tailor is made by {MAKER} (&ldquo;we&rdquo;). This page explains what the app stores, why, and the choices you have.</p>

      <h2>What you enter in the app</h2>
      <ul>
        <li><strong>Your account:</strong> your email address and password. Sign-in is handled by Google Firebase Authentication, and we never see your password.</li>
        <li><strong>Your shop profile:</strong> shop name, address and tagline.</li>
        <li><strong>Your customers and work:</strong> customer names, phone numbers and addresses, body measurements, stitching orders, delivery dates, amounts, advance and balance, and invoice records.</li>
        <li><strong>Your plan:</strong> the plan you choose and, for paid plans, the photo of the payment receipt you upload so the payment can be checked.</li>
      </ul>

      <h2>What stays on your phone</h2>
      <ul>
        <li>Your shop logo and profile photo are saved as files on your phone, not uploaded.</li>
        <li>Your app language and setup choices.</li>
        <li>If you turn on &ldquo;Remember me&rdquo; at login, your email and password are saved on your phone so you do not have to type them again. Leave it off on a shared phone.</li>
      </ul>

      <h2>Why we use it</h2>
      <p>Only to run the app for you: to show your customers, orders and bills on your account, to make your PDF invoices, and to check plan payments. The app shows no ads and has no advertising or analytics tracking. We do not sell your data.</p>

      <h2>Where it is stored and who processes it</h2>
      <p>Your account data is stored in Google Firebase (Cloud Firestore and Cloud Storage), a service of Google that processes it for us. The app also uses Firebase App Check with Google Play Integrity to confirm that requests come from the genuine app. Data is sent over encrypted connections.</p>

      <h2>Sharing</h2>
      <p>We do not share your data with anyone else. When you share an invoice to WhatsApp or another app, you choose who receives it.</p>

      <h2>Your customers&rsquo; details</h2>
      <p>You enter your customers&rsquo; details for your own shop&rsquo;s work. Please keep them for that purpose only.</p>

      <h2>Permissions</h2>
      <p>The app uses the internet to save and load your data. It asks for the camera or your photos only when you choose to add a payment receipt, a shop logo or a profile photo.</p>

      <h2>Keeping and deleting data</h2>
      <p>You can delete your account in the app. To have all of your shop&rsquo;s data deleted, email us. See <a href="/delete-account/">Delete your account</a>.</p>

      <h2>Children</h2>
      <p>Assan Tailor is a business app and is not meant for children.</p>

      <h2>Changes</h2>
      <p>If this policy changes, we will update this page and the date at the top.</p>

      <h2>Contact</h2>
      <Contact />
    </LegalPage>
  );
}
