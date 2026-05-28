//+------------------------------------------------------------------+
//| StatArbitrage.mqh                                                |
//| Strategia 13: z-score tra XAUUSD.s e simbolo correlato.          |
//| Il segnale apre la gamba XAU; la seconda gamba va abilitata      |
//| solo se il broker supporta pienamente il simbolo secondario.     |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CStatArbitrageStrategy : public CStrategyBase
{
private:
   string m_pair_symbol;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size, const string pair_symbol)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_pair_symbol = pair_symbol;
      if(enabled)
         SymbolSelect(m_pair_symbol, true);
      return true;
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      MqlRates a[], b[];
      ArraySetAsSeries(a, true);
      ArraySetAsSeries(b, true);
      if(CopyRates(m_symbol, PERIOD_M1, 1, 120, a) < 120 || CopyRates(m_pair_symbol, PERIOD_M1, 1, 120, b) < 120)
         return false;

      double spread[];
      ArrayResize(spread, 80);
      double mean = 0.0;
      for(int i = 0; i < 80; i++)
      {
         double ratio = a[i].close / MathMax(0.00001, b[i].close);
         spread[i] = ratio;
         mean += ratio;
      }
      mean /= 80.0;

      double variance = 0.0;
      for(int i = 0; i < 80; i++)
         variance += MathPow(spread[i] - mean, 2.0);
      double stdev = MathSqrt(variance / 80.0);
      if(stdev <= 0.0)
         return false;

      double z = (spread[0] - mean) / stdev;
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      signal.symbol = m_symbol;
      signal.strategy = "STAT_ARB_XAU_LEG";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 35.0;
      signal.tp_pips = 20.0;

      if(z > 2.5)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = bid - PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      if(z < -2.5)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ask + PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      return false;
   }
};
