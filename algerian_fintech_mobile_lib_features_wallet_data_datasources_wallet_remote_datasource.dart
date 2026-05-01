import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';
import '../../domain/entities/transaction_entity.dart';

abstract class WalletRemoteDatasource {
  Future<WalletStatsModel> getWalletStats();
  Future<List<TransactionModel>> getTransactions({
    int page = 1,
    int limit = 20,
    TxCategory? category,
  });
}

class WalletRemoteDatasourceImpl implements WalletRemoteDatasource {
  const WalletRemoteDatasourceImpl(this._dio);
  final Dio _dio;

  @override
  Future<WalletStatsModel> getWalletStats() async {
    try {
      final response = await _dio.get(ApiEndpoints.walletStats);
      final data = (response.data as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      return WalletStatsModel.fromJson(data);
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  @override
  Future<List<TransactionModel>> getTransactions({
    int page = 1,
    int limit = 20,
    TxCategory? category,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (category != null) 'category': _categoryToString(category),
      };

      final response = await _dio.get(
        ApiEndpoints.transactions,
        queryParameters: queryParams,
      );

      final data = (response.data as Map<String, dynamic>)['data']
          as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>;
      return items
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      _handleError(e);
    }
  }

  static String _categoryToString(TxCategory c) => switch (c) {
        TxCategory.p2pSend    => 'p2p_send',
        TxCategory.p2pReceive => 'p2p_receive',
        TxCategory.bill       => 'bill',
        TxCategory.qrPay      => 'qr_pay',
        TxCategory.recharge   => 'recharge',
        TxCategory.fee        => 'fee',
        TxCategory.refund     => 'refund',
      };

  Never _handleError(DioException e) {
    if (e.error is NetworkException)      throw e.error as NetworkException;
    if (e.error is UnauthorizedException) throw e.error as UnauthorizedException;
    if (e.error is ServerException)       throw e.error as ServerException;
    throw ServerException(
      message: (e.response?.data as Map?)?['message'] as String? ?? 'Erreur',
      statusCode: e.response?.statusCode,
    );
  }
}
