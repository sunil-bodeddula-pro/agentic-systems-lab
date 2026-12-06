import {SystemStatusPanel} from './SystemStatusPanel';

export function App() {
  return (
    <main className="console">
      <header className="console-header">
        <h1>Healthcare — Clinic Scheduling & Prior Authorization</h1>
        <p>Patients, encounters, prior-auth requests and appointments (synthetic data only). Agents draft; clinicians decide.</p>
      </header>
      <SystemStatusPanel />
    </main>
  );
}
