import { PLAY } from '../data/site';

// The page's one download CTA: "Get it on Google Play".
export default function PlayBadge({ small = false }: { small?: boolean }) {
  const icon = small ? 18 : 22;
  return (
    <a href={PLAY} className={small ? 'play-badge play-badge-sm' : 'play-badge'} target="_blank" rel="noopener">
      <img src="/assets/googleplay.svg" width={icon} height={icon} alt="" />
      <span><small>Get it on</small><strong>Google Play</strong></span>
    </a>
  );
}
