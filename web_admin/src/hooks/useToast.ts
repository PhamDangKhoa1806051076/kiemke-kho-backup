import { useCallback, useEffect, useRef, useState } from 'react';

/** Reusable toast notification hook with automatic timeout cleanup. */
export function useToast(durationMs = 3500) {
  const [message, setMessage] = useState<string | null>(null);
  const timerRef = useRef<number | null>(null);

  const clearTimer = useCallback(() => {
    if (timerRef.current !== null) {
      window.clearTimeout(timerRef.current);
      timerRef.current = null;
    }
  }, []);

  const showToast = useCallback(
    (text: string) => {
      clearTimer();
      setMessage(text);
      timerRef.current = window.setTimeout(() => {
        setMessage(null);
        timerRef.current = null;
      }, durationMs);
    },
    [clearTimer, durationMs],
  );

  useEffect(() => clearTimer, [clearTimer]);

  return { toast: message, showToast };
}
