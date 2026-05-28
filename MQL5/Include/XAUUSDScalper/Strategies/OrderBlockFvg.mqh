//+------------------------------------------------------------------+
//| OrderBlockFvg.mqh                                                |
//| Strategia 10: approssimazione SMC con Break of Structure e FVG.  |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class COrderBlockFvgStrategy : public CStrategyBase
{
public:
   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      MqlRates r[];
      ArraySetAsSeries(r, true);
      if(CopyRates(m_symbol, m_timeframe, 1, 12, r) < 12)
         return false;

      double recent_high = r[3].high;
      double recent_low = r[3].low;
      for(int i = 4; i < 12; i++)
      {
         recent_high = MathMax(recent_high, r[i].high);
         recent_low = MathMin(recent_low, r[i].low);
      }

      bool bos_up = r[0].close > recent_high;
      bool bos_down = r[0].close < recent_low;
      bool bullish_fvg = r[2].high < r[0].low;
      bool bearish_fvg = r[2].low > r[0].high;

      signal.symbol = m_symbol;
      signal.strategy = "OB_FVG";
      signal.order_mode = ORDER_MODE_PENDING_LIMIT;
      signal.expiration_minutes = 60;

      if(bos_up && bullish_fvg)
      {
         double entry = (r[2].high + r[0].low) / 2.0;
         signal.direction = SIGNAL_BUY;
         signal.entry = entry;
         signal.stop_loss = r[2].low - PipToPrice(2.0, m_pip_size);
         signal.take_profit = entry + MathAbs(entry - signal.stop_loss) * 3.0;
         signal.sl_pips = MathAbs(entry - signal.stop_loss) / m_pip_size;
         signal.tp_pips = MathAbs(signal.take_profit - entry) / m_pip_size;
         return true;
      }

      if(bos_down && bearish_fvg)
      {
         double entry = (r[2].low + r[0].high) / 2.0;
         signal.direction = SIGNAL_SELL;
         signal.entry = entry;
         signal.stop_loss = r[2].high + PipToPrice(2.0, m_pip_size);
         signal.take_profit = entry - MathAbs(signal.stop_loss - entry) * 3.0;
         signal.sl_pips = MathAbs(signal.stop_loss - entry) / m_pip_size;
         signal.tp_pips = MathAbs(entry - signal.take_profit) / m_pip_size;
         return true;
      }

      return false;
   }
};
