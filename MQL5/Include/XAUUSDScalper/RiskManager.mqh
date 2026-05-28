//+------------------------------------------------------------------+
//| RiskManager.mqh                                                  |
//| Calcolo lotti basato su equity realtime, tick value e stop loss. |
//+------------------------------------------------------------------+
#property strict

#include "AccountMonitor.mqh"

class CRiskManager
{
private:
   string m_symbol;
   double m_pip_size;
   double m_risk_percent;
   double m_fixed_lot;

public:
   void Configure(const string symbol, const double pip_size, const double risk_percent, const double fixed_lot)
   {
      m_symbol = symbol;
      m_pip_size = pip_size;
      m_risk_percent = risk_percent;
      m_fixed_lot = fixed_lot;
   }

   double NormalizeLots(const string symbol, const double lots) const
   {
      double min_lot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double max_lot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double step = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);
      double normalized = MathMax(min_lot, MathMin(max_lot, lots));
      if(step > 0.0)
         normalized = MathFloor(normalized / step) * step;
      return NormalizeDouble(normalized, 2);
   }

   double CalculateLots(const string symbol, const double sl_pips, const CAccountMonitor &account) const
   {
      if(m_risk_percent <= 0.0 || sl_pips <= 0.0)
         return NormalizeLots(symbol, m_fixed_lot);

      double tick_value = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
      double tick_size = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      if(tick_value <= 0.0 || tick_size <= 0.0)
         return NormalizeLots(symbol, m_fixed_lot);

      double risk_money = account.Equity() * m_risk_percent / 100.0;
      double sl_price = sl_pips * m_pip_size;
      double loss_per_lot = sl_price / tick_size * tick_value;
      if(loss_per_lot <= 0.0)
         return NormalizeLots(symbol, m_fixed_lot);

      return NormalizeLots(symbol, risk_money / loss_per_lot);
   }
};
