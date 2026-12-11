import { Injectable } from '@nestjs/common';
import { PushNotificationService } from './services/push-notification.service';
import { EmailNotificationService } from './services/email-notification.service';

/** FR-12: fan-out notifications across channels for key booking/payment events. */
@Injectable()
export class NotificationsService {
  constructor(
    private readonly push: PushNotificationService,
    private readonly email: EmailNotificationService,
  ) {}

  async notifyBookingConfirmed(userId: string, bookingId: string) {
    await this.push.send(userId, 'Booking Confirmed', `Your booking ${bookingId} is confirmed.`);
  }

  async notifyBookingEndingSoon(userId: string, bookingId: string) {
    await this.push.send(userId, 'Booking Ending Soon', `Booking ${bookingId} ends soon.`);
  }

  async notifyExtensionStatus(userId: string, bookingId: string, approved: boolean) {
    await this.push.send(
      userId,
      'Extension ' + (approved ? 'Approved' : 'Rejected'),
      `Your extension request for booking ${bookingId} was ${approved ? 'approved' : 'rejected'}.`,
    );
  }

  async notifyPaymentSuccess(userId: string, bookingId: string) {
    await this.push.send(userId, 'Payment Success', `Payment for booking ${bookingId} was successful.`);
    await this.email.send(userId, 'Payment Receipt', `Your payment for booking ${bookingId} succeeded.`);
  }
}
