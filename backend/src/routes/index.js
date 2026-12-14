import { Router } from 'express';

import bookingRoutes from './booking.routes.js';
import paymentRoutes from './payment.routes.js';
import chatRoutes from './chat.routes.js';
import reviewRoutes from './review.routes.js';
import notificationRoutes from './notification.routes.js';

const api = Router();

api.use('/bookings', bookingRoutes);
api.use('/payments', paymentRoutes);
api.use('/chat', chatRoutes);
api.use('/reviews', reviewRoutes);
api.use('/notifications', notificationRoutes);

export default api;
