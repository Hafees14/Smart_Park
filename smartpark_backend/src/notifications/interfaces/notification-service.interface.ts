/**
 * Strategy pattern (Dependency Inversion): NotificationsService depends on this
 * abstraction, not on any specific channel implementation.
 */
export interface INotificationService {
  send(userId: string, title: string, body: string, data?: Record<string, any>): Promise<void>;
}
