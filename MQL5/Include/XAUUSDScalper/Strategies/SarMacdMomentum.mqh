//+------------------------------------------------------------------+
//| SarMacdMomentum.mqh                                              |
//| Strategia 5: flip Parabolic SAR confermato da MACD veloce.       |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CSarMacdMomentumStrategy : public CStrategyBase
{
private:
   int m_sar;
   int m_macd;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_sar = iSAR(symbol, timeframe, 0.02, 0.2);
      m_macd = iMACD(symbol, timeframe, 5, 13, 1, PRICE_CLOSE);
      return (!enabled || (m_sar != INVALID_HANDLE && m_macd != INVALID_HANDLE));
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      double sar[], macd_main[], macd_signal[];
      MqlRates rates[];
      ArraySetAsSeries(sar, true);
      ArraySetAsSeries(macd_main, true);
      ArraySetAsSeries(macd_signal, true);
      ArraySetAsSeries(rates, true);
      if(CopyBuffer(m_sar, 0, 1, 3, sar) < 3 || CopyBuffer(m_macd, 0, 1, 3, macd_main) < 3 ||
         CopyBuffer(m_macd, 1, 1, 3, macd_signal) < 3 || CopyRates(m_symbol, m_timeframe, 1, 3, rates) < 3)
         return false;

      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      bool sar_buy_flip = sar[1] > rates[1].close && sar[0] < rates[0].close;
      bool sar_sell_flip = sar[1] < rates[1].close && sar[0] > rates[0].close;

      signal.symbol = m_symbol;
      signal.strategy = "SAR_MACD";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 14.0;
      signal.tp_pips = 22.0;

      if(sar_buy_flip && macd_main[0] > macd_signal[0] && macd_main[0] > 0.0)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ask + PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      if(sar_sell_flip && macd_main[0] < macd_signal[0] && macd_main[0] < 0.0)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = bid - PipToPrice(signal.tp_pips, m_pip_size);
         return true;
      }

      return false;
   }
};
