export default function AdminHeader() {
  return (
    <header>
      <div className="bar">
        <a href="/" aria-label="AirVault admin home">
          <svg
            aria-hidden="true"
            viewBox="-100 -100 200 200"
            width="32"
            height="32"
            fill="currentColor"
          >
            {[0, 120, 240].map((angle) => (
              <path
                key={angle}
                transform={`rotate(${angle})`}
                d="M2 -14C-24 -60 1 -110 56 -88Q88 -76 91 -45Q41 -52 14 0Z"
              />
            ))}
            <circle r="12" />
          </svg>
          AirVault
        </a>
        <span>Admin console</span>
      </div>
    </header>
  );
}
