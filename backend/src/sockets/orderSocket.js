const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');

let ioInstance = null;

/**
 * Khởi tạo Socket.io gắn vào HTTP server của Express.
 * Tự động xác thực JWT từ handshake để đưa client vào phòng `user:<id>` và `admin_room`.
 */
const initSocket = (httpServer) => {
  ioInstance = new Server(httpServer, {
    cors: {
      origin: '*',
      methods: ['GET', 'POST', 'PUT', 'DELETE'],
    },
  });

  ioInstance.on('connection', (socket) => {
    const token =
      socket.handshake.auth?.token ||
      socket.handshake.headers?.authorization?.replace('Bearer ', '');

    if (token) {
      try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET);
        if (decoded?.id) {
          socket.join(`user:${decoded.id}`);
        }
        if (decoded?.role === 'admin') {
          socket.join('admin_room');
        }
      } catch (_) {
        // Token không hợp lệ hoặc hết hạn: bỏ qua join room
      }
    }
  });

  return ioInstance;
};

const emitNewOrder = (order) => {
  if (!ioInstance || !order) return;
  ioInstance.to('admin_room').emit('new_order', order);
};

const emitOrderUpdated = (order) => {
  if (!ioInstance || !order) return;
  ioInstance.to('admin_room').emit('order_updated', order);

  const userId =
    order.user && typeof order.user === 'object'
      ? order.user._id?.toString()
      : order.user?.toString();
  if (userId) {
    ioInstance.to(`user:${userId}`).emit('order_updated', order);
  }
};

module.exports = {
  initSocket,
  emitNewOrder,
  emitOrderUpdated,
};
