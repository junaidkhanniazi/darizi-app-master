import FeaturePage from '../../../components/FeaturePage';
import { pageMeta } from '../../../data/meta';
import { PAGES } from '../../../data/site';

export const metadata = pageMeta(PAGES.orders);

export default function Page() {
  return <FeaturePage id="orders" />;
}
