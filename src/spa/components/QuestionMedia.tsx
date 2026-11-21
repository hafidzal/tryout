export function QuestionMedia({ url }: { url: string }) {
  if (url.startsWith("/questions/") && url.endsWith(".wav")) {
    return (
      <audio aria-label="Audio soal listening" className="mt-4 w-full" controls preload="none">
        <source src={url} type="audio/wav" />
        Browser ini tidak dapat memutar audio.
      </audio>
    );
  }

  return (
    <img
      src={url}
      alt="Ilustrasi soal"
      className="mt-4 h-auto max-w-full rounded-xl border border-line"
    />
  );
}
