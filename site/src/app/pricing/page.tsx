import FeaturePage from '../../components/FeaturePage';
import Plans from '../../components/Plans';
import { pageMeta } from '../../data/meta';
import { PAGES } from '../../data/site';

export const metadata = pageMeta(PAGES.pricing);

export default function Page() {
  return <FeaturePage id="pricing" art={<Plans />} />;
}
