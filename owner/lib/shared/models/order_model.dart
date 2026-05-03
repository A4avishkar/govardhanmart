import 'cart_item_model.dart';
import 'address_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  outForDelivery,
  delivered,
  cancelled,
  returned
}

String orderStatusToString(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return 'Pending';
    case OrderStatus.confirmed:
      return 'Confirmed';
    case OrderStatus.processing:
      return 'Processing';
    case OrderStatus.outForDelivery:
      return 'Out For Delivery';
    case OrderStatus.delivered:
      return 'Delivered';
    case OrderStatus.cancelled:
      return 'Cancelled';
    case OrderStatus.returned:
      return 'Returned';
  }
}

OrderStatus orderStatusFromString(String status) {
  switch (status) {
    case 'Pending':
      return OrderStatus.pending;
    case 'Confirmed':
      return OrderStatus.confirmed;
    case 'Processing':
      return OrderStatus.processing;
    case 'Out For Delivery':
      return OrderStatus.outForDelivery;
    case 'Delivered':
      return OrderStatus.delivered;
    case 'Cancelled':
      return OrderStatus.cancelled;
    case 'Returned':
      return OrderStatus.returned;
    default:
      return OrderStatus.pending;
  }
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded
}

String paymentStatusToString(PaymentStatus status) {
  switch (status) {
    case PaymentStatus.pending:
      return 'Pending';
    case PaymentStatus.paid:
      return 'Paid';
    case PaymentStatus.failed:
      return 'Failed';
    case PaymentStatus.refunded:
      return 'Refunded';
  }
}

PaymentStatus paymentStatusFromString(String status) {
  switch (status) {
    case 'Pending':
      return PaymentStatus.pending;
    case 'Paid':
    case 'SuccessFull':
      return PaymentStatus.paid;
    case 'Failed':
      return PaymentStatus.failed;
    case 'Refunded':
      return PaymentStatus.refunded;
    default:
      return PaymentStatus.pending;
  }
}

enum PaymentMethod {
  cashOnDelivery,
  onlinePayment,
  wallet
}

class OrderModel {
  final String id;
  final String userId;
  final List<CartItemModel> items;
  final double subtotal;
  final double deliveryCharge;
  final double total;
  final AddressModel deliveryAddress;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final PaymentMethod paymentMethod;
  final String? paymentId;
  final DateTime orderDate;
  final DateTime? deliveryDate;
  final String? deliveryPersonName;
  final String? deliveryPersonPhone;
  final String? trackingNumber;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String userName;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.deliveryAddress,
    required this.status,
    required this.paymentStatus,
    required this.paymentMethod,
    this.paymentId,
    required this.orderDate,
    this.deliveryDate,
    this.deliveryPersonName,
    this.deliveryPersonPhone,
    this.trackingNumber,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    required this.userName,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  String get statusText {
    switch (status) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.returned:
        return 'Returned';
    }
  }

  String get paymentStatusText {
    switch (paymentStatus) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }

  String get paymentMethodText {
    switch (paymentMethod) {
      case PaymentMethod.cashOnDelivery:
        return 'Cash on Delivery';
      case PaymentMethod.onlinePayment:
        return 'Online Payment';
      case PaymentMethod.wallet:
        return 'Wallet';
    }
  }

  Color get statusColor {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.confirmed:
        return Colors.blue;
      case OrderStatus.processing:
        return Colors.purple;
      case OrderStatus.outForDelivery:
        return Colors.indigo;
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.red;
      case OrderStatus.returned:
        return Colors.red;
    }
  }

  bool get canCancel => status == OrderStatus.pending || status == OrderStatus.confirmed;
  bool get canTrack => status != OrderStatus.cancelled && status != OrderStatus.returned;
  bool get isDelivered => status == OrderStatus.delivered;
  bool get isCancelled => status == OrderStatus.cancelled;

  OrderModel copyWith({
    String? id,
    String? userId,
    List<CartItemModel>? items,
    double? subtotal,
    double? deliveryCharge,
    double? total,
    AddressModel? deliveryAddress,
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    PaymentMethod? paymentMethod,
    String? paymentId,
    DateTime? orderDate,
    DateTime? deliveryDate,
    String? deliveryPersonName,
    String? deliveryPersonPhone,
    String? trackingNumber,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userName,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      total: total ?? this.total,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentId: paymentId ?? this.paymentId,
      orderDate: orderDate ?? this.orderDate,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      deliveryPersonName: deliveryPersonName ?? this.deliveryPersonName,
      deliveryPersonPhone: deliveryPersonPhone ?? this.deliveryPersonPhone,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userName: userName ?? this.userName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'deliveryCharge': deliveryCharge,
      'total': total,
      'deliveryAddress': deliveryAddress.toJson(),
      'status': orderStatusToString(status),
      'paymentStatus': paymentStatusToString(paymentStatus),
      'paymentMethod': paymentMethod.name,
      'paymentId': paymentId,
      'orderDate': orderDate.toIso8601String(),
      'deliveryDate': deliveryDate?.toIso8601String(),
      'deliveryPersonName': deliveryPersonName,
      'deliveryPersonPhone': deliveryPersonPhone,
      'trackingNumber': trackingNumber,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'userName': userName,
    };
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is String) return DateTime.parse(value);
      return DateTime.now();
    }

    return OrderModel(
      id: json['id'],
      userId: json['userId'],
      items: (json['items'] as List).map((item) => CartItemModel.fromJson(item)).toList(),
      subtotal: json['subtotal'].toDouble(),
      deliveryCharge: json['deliveryCharge'].toDouble(),
      total: json['total'].toDouble(),
      deliveryAddress: AddressModel.fromJson(json['deliveryAddress']),
      status: orderStatusFromString(json['status']),
      paymentStatus: paymentStatusFromString(json['paymentStatus']),
      paymentMethod: PaymentMethod.values.firstWhere((e) => e.name == json['paymentMethod']),
      paymentId: json['paymentId'],
      orderDate: parseDate(json['orderDate']),
      deliveryDate: json['deliveryDate'] != null ? parseDate(json['deliveryDate']) : null,
      deliveryPersonName: json['deliveryPersonName'],
      deliveryPersonPhone: json['deliveryPersonPhone'],
      trackingNumber: json['trackingNumber'],
      notes: json['notes'],
      createdAt: parseDate(json['createdAt']),
      updatedAt: parseDate(json['updatedAt']),
      userName: json['userName'] ?? '',
    );
  }
} 