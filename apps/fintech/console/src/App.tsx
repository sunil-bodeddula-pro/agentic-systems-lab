import {SystemStatusPanel} from './SystemStatusPanel';

export function App() {
  return (
    <main className="console">
      <header className="console-header">
        <h1>Fintech — Payments & Disputes Back Office</h1>
        <p>Accounts, transactions, disputes and refunds. Agents draft; analysts and managers decide.</p>
      </header>
      <SystemStatusPanel />
    </main>
  );
}
