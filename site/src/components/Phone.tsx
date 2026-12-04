// App screenshots rendered by store_assets/web_screens/render.js (640px-wide WebP).
export const SHOT = { width: 640, height: 1385 }; // keep in sync with WEB_WIDTH in render.js

type ShotProps = { name: string; alt: string; eager?: boolean; className?: string };

export function Shot({ name, alt, eager = false, className }: ShotProps) {
  return (
    <img
      src={`/screenshots/${name}.webp`}
      width={SHOT.width}
      height={SHOT.height}
      alt={alt}
      className={className}
      loading={eager ? undefined : 'lazy'}
      decoding="async"
      fetchPriority={eager ? 'high' : undefined}
    />
  );
}

// The same screenshot inside a phone frame.
export default function Phone({ className = '', ...shot }: ShotProps) {
  return (
    <div className={`phone ${className}`}>
      <Shot {...shot} />
    </div>
  );
}
