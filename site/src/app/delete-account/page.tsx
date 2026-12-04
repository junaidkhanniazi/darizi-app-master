import { pageMeta } from '../../data/meta';
import LegalPage from '../../components/LegalPage';
import { PAGES, EMAIL, APP_NAME } from '../../data/site';

export const metadata = pageMeta(PAGES.deleteAccount);

export default function DeleteAccount() {
  return (
    <LegalPage page={PAGES.deleteAccount} heading="Delete your account" dated>
      <h2>In the app</h2>
      <ol>
        <li>Open Assan Tailor and go to <strong>Profile</strong>.</li>
        <li>Tap <strong>Delete Account</strong>.</li>
        <li>Enter your email and password to confirm.</li>
      </ol>
      <p>Your account is deleted and you are signed out.</p>

      <h2>By email</h2>
      <p>
        You can also email <a href={`mailto:${EMAIL}?subject=${encodeURIComponent(`Delete my ${APP_NAME} account`)}`}>{EMAIL}</a> from
        the email address you signed up with and ask us to delete your account and its data.
      </p>
    </LegalPage>
  );
}
