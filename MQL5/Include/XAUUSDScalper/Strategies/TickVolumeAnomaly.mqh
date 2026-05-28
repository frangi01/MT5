//+------------------------------------------------------------------+
//| TickVolumeAnomaly.mqh                                            |
//| Strategia 11: pin bar con volume tick anomalo contro la coda.    |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CTickVolumeAnomalyStrategy : public CStrategyBase
{
public:
   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      MqlRates r[];
      ArraySetAsSeries(r, true);
      if(CopyRates(m_symbol, m_timeframe, 1, 35, r) < 35)
         return false;

      double avg_volume = 0.0;
      for(int i = 1; i < 35; i++)
         avg_volume += (double)r[i].tick_volume;
      avg_volume /= 34.0;

      double body = MathAbs(r[0].close - r[0].open);
      double upper_wick = r[0].high - MathMax(r[0].close, r[0].open);
      double lower_wick = MathMin(r[0].close, r[0].open) - r[0].low;
      bool volume_spike = (double)r[0].tick_volume > avg_volume * 3.0;
      if(!volume_spike || body <= 0.0)
         return false;

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      signal.symbol = m_symbol;
      signal.strategy = "TICK_VOL_ANOMALY";
      signal.order_mode = ORDER_MODE_MARKET;

      if(upper_wick > body * 3.0 && upper_wick > lower_wick * 1.5)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = r[0].high + PipToPrice(2.0, m_pip_size);
         signal.take_profit = bid - upper_wick * 0.5;
         signal.sl_pips = MathAbs(signal.stop_loss - bid) / m_pip_size;
         signal.tp_pips = MathAbs(bid - signal.take_profit) / m_pip_size;
         return true;
      }

      if(lower_wick > body * 3.0 && lower_wick > upper_wick * 1.5)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = r[0].low - PipToPrice(2.0, m_pip_size);
         signal.take_profit = ask + lower_wick * 0.5;
         signal.sl_pips = MathAbs(ask - signal.stop_loss) / m_pip_size;
         signal.tp_pips = MathAbs(signal.take_profit - ask) / m_pip_size;
         return true;
      }

      return false;
   }
};
