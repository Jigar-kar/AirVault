import Overview from "./views/Overview.jsx";

export default function App() {
  return (
    <div className="min-h-screen bg-fog text-steel">
      <main className="mx-auto flex min-h-screen w-full max-w-3xl items-center justify-center px-5 py-12">
        <Overview />
      </main>
    </div>
  );
}
