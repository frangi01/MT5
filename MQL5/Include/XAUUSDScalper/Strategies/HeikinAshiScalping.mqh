//+------------------------------------------------------------------+
//| HeikinAshiScalping.mqh                                           |
//| Strategia 6: due candele Heikin Ashi nella stessa direzione.     |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CHeikinAshiScalpingStrategy : public CStrategyBase
{
private:
   void Heikin(const MqlRates &prev, const MqlRates &bar, double &ha_open, double &ha_close)
   {
      double prev_close = (prev.open + prev.high + prev.low + prev.close) / 4.0;
      double prev_open = (prev.open + prev.close) / 2.0;
      ha_open = (prev_open + prev_close) / 2.0;
      ha_close = (bar.open + bar.high + bar.low + bar.close) / 4.0;
   }

public:
   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      MqlRates rates[];
      ArraySetAsSeries(rates, true);
      if(CopyRates(m_symbol, m_timeframe, 1, 4, rates) < 4)
         return false;

      double ha_open_0, ha_close_0, ha_open_1, ha_close_1;
      Heikin(rates[1], rates[0], ha_open_0, ha_close_0);
      Heikin(rates[2], rates[1], ha_open_1, ha_close_1);

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      signal.symbol = m_symbol;
      signal.strategy = "HEIKIN_ASHI";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 12.0;
      signal.tp_pips = 15.0;

      if(ha_close_0 > ha_open_0 && ha_close_1 > ha_open_1 && rates[0].low >= MathMin(ha_open_0, ha_close_0))
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ask + PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      if(ha_close_0 < ha_open_0 && ha_close_1 < ha_open_1 && rates[0].high <= MathMax(ha_open_0, ha_close_0))
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = bid - PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      return false;
   }
};
