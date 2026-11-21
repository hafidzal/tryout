const mascotAssets = {
  face: "mascot-face-icon.png",
  wave: "mascot-wave.webp",
  read: "mascot-read.webp",
  test: "mascot-test.webp",
  cheer: "mascot-cheer.webp",
  think: "mascot-think.webp",
} as const;

export function Mascot({
  pose,
  size,
  className = "",
}: {
  pose: keyof typeof mascotAssets;
  size: number;
  className?: string;
}) {
  return (
    <img
      src={`/brand/${mascotAssets[pose]}`}
      alt=""
      width={size}
      height={size}
      className={`shrink-0 object-contain ${className}`}
    />
  );
}

export function Wordmark() {
  return (
    <span className="flex min-w-0 items-center gap-2.5 leading-tight">
      <Mascot pose="face" size={44} className="rounded-xl bg-[#fff0e1] p-1" />
      <span>
        <span className="block text-base font-extrabold tracking-tight sm:text-lg">Tryout SMA</span>
        <span className="block text-xs font-bold text-accent sm:text-sm">Unggulan</span>
      </span>
    </span>
  );
}

const schoolAssets = {
  kemala: "school-kemala-outline.webp",
  taruna: "school-taruna-outline.webp",
  pradita: "school-pradita-outline.png",
} as const;

export function SchoolMark({
  school,
  size,
  className = "",
}: {
  school: keyof typeof schoolAssets;
  size: number;
  className?: string;
}) {
  return (
    <img
      src={`/brand/${schoolAssets[school]}`}
      alt=""
      width={size}
      height={size}
      className={`shrink-0 object-contain ${className}`}
    />
  );
}
