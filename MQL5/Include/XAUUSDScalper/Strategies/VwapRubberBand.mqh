//+------------------------------------------------------------------+
//| VwapRubberBand.mqh                                               |
//| Strategia 3: ingresso contro eccesso di distanza dal VWAP.        |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CVwapRubberBandStrategy : public CStrategyBase
{
private:
   double CalculateVwap(const int bars, double &avg_distance)
   {
      MqlRates rates[];
      ArraySetAsSeries(rates, true);
      if(CopyRates(m_symbol, m_timeframe, 1, bars, rates) < bars)
         return 0.0;

      double pv = 0.0, vol = 0.0, distance_sum = 0.0;
      for(int i = 0; i < bars; i++)
      {
         double typical = (rates[i].high + rates[i].low + rates[i].close) / 3.0;
         double v = (double)MathMax((long)1, rates[i].tick_volume);
         pv += typical * v;
         vol += v;
      }
      if(vol <= 0.0)
         return 0.0;

      double vwap = pv / vol;
      for(int i = 0; i < bars; i++)
         distance_sum += MathAbs(rates[i].close - vwap) / m_pip_size;
      avg_distance = distance_sum / bars;
      return vwap;
   }

public:
   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      double avg_distance = 0.0;
      double vwap = CalculateVwap(80, avg_distance);
      if(vwap <= 0.0 || avg_distance <= 0.0)
         return false;

      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double close = iClose(m_symbol, m_timeframe, 1);
      double distance = MathAbs(close - vwap) / m_pip_size;
      if(distance < avg_distance * 2.2)
         return false;

      signal.symbol = m_symbol;
      signal.strategy = "VWAP_RUBBER";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = MathMax(16.0, distance * 0.55);
      signal.take_profit = vwap;

      if(close > vwap)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.tp_pips = MathAbs(bid - vwap) / m_pip_size;
         return true;
      }

      signal.direction = SIGNAL_BUY;
      signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
      signal.tp_pips = MathAbs(vwap - ask) / m_pip_size;
      return true;
   }
};
