export default function AdminHeader() {
  return (
    <header className="border-b border-white/10 bg-steel text-white">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-5 sm:px-8 lg:px-12">
        <a
          className="flex items-center gap-3"
          href="/"
          aria-label="AirVault Admin home"
        >
          <span className="brand-mark" aria-hidden="true">
            A
          </span>
          <span className="text-sm font-bold uppercase tracking-[0.12em]">
            AirVault <span className="font-normal text-white/55">/ Admin</span>
          </span>
        </a>
        <div className="flex items-center gap-2 text-xs text-white/65">
          <span className="h-2 w-2 rounded-full bg-safety" aria-hidden="true" />
          <span>LOCAL CONSOLE</span>
        </div>
      </div>
    </header>
  );
}
