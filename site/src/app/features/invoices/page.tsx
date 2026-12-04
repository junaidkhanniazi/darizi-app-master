import FeaturePage from '../../../components/FeaturePage';
import { pageMeta } from '../../../data/meta';
import { PAGES } from '../../../data/site';

export const metadata = pageMeta(PAGES.invoices);

export default function Page() {
  return <FeaturePage id="invoices" />;
}
