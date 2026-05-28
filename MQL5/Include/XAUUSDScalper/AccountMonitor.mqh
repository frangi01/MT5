//+------------------------------------------------------------------+
//| AccountMonitor.mqh                                               |
//| Legge in tempo reale saldo, equity, margine e drawdown conto.    |
//+------------------------------------------------------------------+
#property strict

class CAccountMonitor
{
private:
   double m_balance;
   double m_equity;
   double m_margin;
   double m_free_margin;
   double m_profit;
   double m_drawdown_percent;

public:
   void Refresh()
   {
      m_balance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_equity = AccountInfoDouble(ACCOUNT_EQUITY);
      m_margin = AccountInfoDouble(ACCOUNT_MARGIN);
      m_free_margin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      m_profit = AccountInfoDouble(ACCOUNT_PROFIT);
      m_drawdown_percent = (m_balance > 0.0 ? (m_balance - m_equity) / m_balance * 100.0 : 0.0);
   }

   double Balance() const { return m_balance; }
   double Equity() const { return m_equity; }
   double FreeMargin() const { return m_free_margin; }

   string BuildDashboard(const string symbol) const
   {
      string text = "XAUUSD Modular Scalper\n";
      text += "Simbolo: " + symbol + "\n";
      text += "Balance realtime: " + DoubleToString(m_balance, 2) + "\n";
      text += "Equity realtime: " + DoubleToString(m_equity, 2) + "\n";
      text += "Free margin: " + DoubleToString(m_free_margin, 2) + "\n";
      text += "Profit aperto: " + DoubleToString(m_profit, 2) + "\n";
      text += "Drawdown conto: " + DoubleToString(m_drawdown_percent, 2) + "%";
      return text;
   }
};
