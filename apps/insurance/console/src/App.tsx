import {SystemStatusPanel} from './SystemStatusPanel';

export function App() {
  return (
    <main className="console">
      <header className="console-header">
        <h1>Insurance — Policy & Claims System</h1>
        <p>Policies, coverages, claims and settlements. Agents draft; adjusters decide.</p>
      </header>
      <SystemStatusPanel />
    </main>
  );
}
