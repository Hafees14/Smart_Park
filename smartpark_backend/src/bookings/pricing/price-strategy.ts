/**
 * Strategy pattern for pricing (Open/Closed Principle): new pricing rules
 * (e.g. seasonal, promo) are added as new classes, not by editing existing ones.
 */
export interface PriceStrategy {
  calculate(pricePerHour: number, durationHours: number, startTime: Date): number;
}

export class StandardPricing implements PriceStrategy {
  calculate(pricePerHour: number, durationHours: number): number {
    return pricePerHour * durationHours;
  }
}

export class WeekendPricing implements PriceStrategy {
  private readonly multiplier = 1.2;
  calculate(pricePerHour: number, durationHours: number): number {
    return pricePerHour * durationHours * this.multiplier;
  }
}

export class PeakHourPricing implements PriceStrategy {
  private readonly multiplier = 1.5;
  calculate(pricePerHour: number, durationHours: number): number {
    return pricePerHour * durationHours * this.multiplier;
  }
}

/** FR-8: Premium buffer minutes are charged at double the normal per-minute rate. */
export class PremiumBufferPricing implements PriceStrategy {
  calculate(pricePerHour: number, durationMinutes: number): number {
    const perMinuteRate = pricePerHour / 60;
    const premiumMultiplier = parseFloat(process.env.PREMIUM_BUFFER_RATE_MULTIPLIER || '2');
    return perMinuteRate * durationMinutes * premiumMultiplier;
  }
}

export function resolvePriceStrategy(startTime: Date): PriceStrategy {
  const day = startTime.getDay(); // 0 = Sunday, 6 = Saturday
  const hour = startTime.getHours();
  const isWeekend = day === 0 || day === 6;
  const isPeak = hour >= 8 && hour <= 10 || hour >= 17 && hour <= 19;

  if (isWeekend) return new WeekendPricing();
  if (isPeak) return new PeakHourPricing();
  return new StandardPricing();
}
