//+------------------------------------------------------------------+
//| MicroSRScalp.mqh                                                 |
//| Strategia 8: breakout di micro supporti/resistenze con Fractals. |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CMicroSRScalpStrategy : public CStrategyBase
{
private:
   int m_fractals;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_fractals = iFractals(symbol, timeframe);
      return (!enabled || m_fractals != INVALID_HANDLE);
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      double upper[], lower[];
      ArraySetAsSeries(upper, true);
      ArraySetAsSeries(lower, true);
      if(CopyBuffer(m_fractals, 0, 2, 40, upper) < 40 || CopyBuffer(m_fractals, 1, 2, 40, lower) < 40)
         return false;

      double last_upper = 0.0, last_lower = 0.0;
      for(int i = 0; i < 40; i++)
      {
         if(last_upper == 0.0 && upper[i] != EMPTY_VALUE)
            last_upper = upper[i];
         if(last_lower == 0.0 && lower[i] != EMPTY_VALUE)
            last_lower = lower[i];
      }
      if(last_upper <= 0.0 && last_lower <= 0.0)
         return false;

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      signal.symbol = m_symbol;
      signal.strategy = "MICRO_SR";
      signal.order_mode = ORDER_MODE_PENDING_STOP;
      signal.sl_pips = 10.0;
      signal.tp_pips = 10.0;
      signal.expiration_minutes = 20;

      if(last_upper > 0.0 && last_upper > ask)
      {
         signal.direction = SIGNAL_BUY;
         signal.entry = last_upper + PipToPrice(2.0, m_pip_size);
         signal.stop_loss = signal.entry - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = signal.entry + PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      if(last_lower > 0.0 && last_lower < bid)
      {
         signal.direction = SIGNAL_SELL;
         signal.entry = last_lower - PipToPrice(2.0, m_pip_size);
         signal.stop_loss = signal.entry + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = signal.entry - PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      return false;
   }
};
