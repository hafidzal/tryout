type LoadingStateProps = {
  label: string;
  className?: string;
};

export function LoadingState({ label, className = "" }: LoadingStateProps) {
  return (
    <div
      role="status"
      aria-live="polite"
      aria-busy="true"
      className={`flex items-center gap-3 text-sm text-muted ${className}`}
    >
      <span
        aria-hidden="true"
        className="size-5 shrink-0 animate-spin rounded-full border-2 border-[#e9d5c4] border-t-accent"
      />
      <span>{label}</span>
    </div>
  );
}
