import AdminHeader from "./components/AdminHeader.jsx";
import Overview from "./views/Overview.jsx";

export default function App() {
  return (
    <>
      <AdminHeader />
      <main>
        <Overview />
      </main>
    </>
  );
}
