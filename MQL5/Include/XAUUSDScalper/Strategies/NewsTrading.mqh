//+------------------------------------------------------------------+
//| NewsTrading.mqh                                                  |
//| Strategia 9: spike event-driven tramite finestra news manuale.   |
//| Inserire l'orario evento in input per armare ordini stop.        |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CNewsTradingStrategy : public CStrategyBase
{
private:
   datetime m_last_bar_news;
   int m_atr_handle;
   int m_pending_phase;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_last_bar_news = 0;
      m_pending_phase = 0;
      m_atr_handle = iATR(symbol, PERIOD_M1, 14);
      return (!enabled || m_atr_handle != INVALID_HANDLE);
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar_news))
         return false;

      double atr = 0.0;
      double buf[];
      ArraySetAsSeries(buf, true);
      if(CopyBuffer(m_atr_handle, 0, 1, 1, buf) < 1)
         return false;
      atr = buf[0];

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      signal.symbol = m_symbol;
      signal.order_mode = ORDER_MODE_PENDING_STOP;
      signal.sl_pips = 28.0;
      signal.tp_pips = 55.0;
      signal.expiration_minutes = 3;

      if(m_pending_phase == 0)
      {
         signal.strategy = "NEWS_SPIKE_BUY";
         signal.direction = SIGNAL_BUY;
         signal.entry = ask + MathMax(atr * 1.5, PipToPrice(35.0, m_pip_size));
         signal.stop_loss = signal.entry - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = signal.entry + PipToPrice(signal.tp_pips, m_pip_size);
         m_pending_phase = 1;
      }
      else
      {
         signal.strategy = "NEWS_SPIKE_SELL";
         signal.direction = SIGNAL_SELL;
         signal.entry = bid - MathMax(atr * 1.5, PipToPrice(35.0, m_pip_size));
         signal.stop_loss = signal.entry + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = signal.entry - PipToPrice(signal.tp_pips, m_pip_size);
         m_pending_phase = 0;
      }
      return true;
   }
};
