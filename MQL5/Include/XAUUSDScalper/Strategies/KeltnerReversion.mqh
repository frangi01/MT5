//+------------------------------------------------------------------+
//| KeltnerReversion.mqh                                             |
//| Strategia 2: ritorno nel Keltner Channel dopo eccesso ATR.       |
//+------------------------------------------------------------------+
#property strict

#include "../Common.mqh"

class CKeltnerReversionStrategy : public CStrategyBase
{
private:
   int m_ema;
   int m_atr;

public:
   bool Init(const string symbol, const ENUM_TIMEFRAMES timeframe, const bool enabled, const double pip_size)
   {
      CStrategyBase::Init(symbol, timeframe, enabled, pip_size);
      m_ema = iMA(symbol, timeframe, 20, 0, MODE_EMA, PRICE_TYPICAL);
      m_atr = iATR(symbol, timeframe, 20);
      return (!enabled || (m_ema != INVALID_HANDLE && m_atr != INVALID_HANDLE));
   }

   bool Evaluate(STradeSignal &signal)
   {
      ResetSignal(signal);
      if(!m_enabled || !IsNewBar(m_symbol, m_timeframe, m_last_bar))
         return false;

      double ema[], atr[];
      MqlRates rates[];
      ArraySetAsSeries(ema, true);
      ArraySetAsSeries(atr, true);
      ArraySetAsSeries(rates, true);
      if(CopyBuffer(m_ema, 0, 1, 3, ema) < 3 || CopyBuffer(m_atr, 0, 1, 3, atr) < 3 ||
         CopyRates(m_symbol, m_timeframe, 1, 3, rates) < 3)
         return false;

      double upper_prev = ema[1] + atr[1] * 2.2;
      double lower_prev = ema[1] - atr[1] * 2.2;
      double upper_now = ema[0] + atr[0] * 2.2;
      double lower_now = ema[0] - atr[0] * 2.2;
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);

      signal.symbol = m_symbol;
      signal.strategy = "KELTNER_REV";
      signal.order_mode = ORDER_MODE_MARKET;
      signal.sl_pips = 18.0;

      if(rates[1].close > upper_prev && rates[0].close < upper_now && rates[0].close < rates[0].open)
      {
         signal.direction = SIGNAL_SELL;
         signal.stop_loss = bid + PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ema[0];
         signal.tp_pips = MathAbs(bid - ema[0]) / m_pip_size;
         return true;
      }

      if(rates[1].close < lower_prev && rates[0].close > lower_now && rates[0].close > rates[0].open)
      {
         signal.direction = SIGNAL_BUY;
         signal.stop_loss = ask - PipToPrice(signal.sl_pips, m_pip_size);
         signal.take_profit = ema[0];
         signal.tp_pips = MathAbs(ema[0] - ask) / m_pip_size;
         return true;
      }

      return false;
   }
};
