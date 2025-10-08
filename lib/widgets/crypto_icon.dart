import 'package:flutter/material.dart';

class CryptoIcon extends StatelessWidget {
  final String symbol;
  final double size;
  final Color? backgroundColor;

  const CryptoIcon({
    super.key,
    required this.symbol,
    this.size = 40.0,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? _getBackgroundColor(symbol),
        borderRadius: BorderRadius.circular(size / 2),
        boxShadow: [
          BoxShadow(
            color: _getBackgroundColor(symbol).withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: _getIconWidget(symbol, size),
      ),
    );
  }

  Color _getBackgroundColor(String symbol) {
    switch (symbol.toUpperCase()) {
      case 'BTC':
        return const Color(0xFFF7931A); // Bitcoin orange
      case 'ETH':
        return const Color(0xFF627EEA); // Ethereum blue
      case 'SOL':
        return const Color(0xFF14F195); // Solana green
      default:
        return Colors.grey;
    }
  }

  Widget _getIconWidget(String symbol, double size) {
    switch (symbol.toUpperCase()) {
      case 'BTC':
        return _buildBitcoinIcon(size);
      case 'ETH':
        return _buildEthereumIcon(size);
      case 'SOL':
        return _buildSolanaIcon(size);
      default:
        return Text(
          symbol.substring(0, 1),
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.4,
            fontWeight: FontWeight.bold,
          ),
        );
    }
  }

  Widget _buildBitcoinIcon(double size) {
    return CustomPaint(
      size: Size(size * 0.6, size * 0.6),
      painter: BitcoinIconPainter(),
    );
  }

  Widget _buildEthereumIcon(double size) {
    return CustomPaint(
      size: Size(size * 0.6, size * 0.6),
      painter: EthereumIconPainter(),
    );
  }

  Widget _buildSolanaIcon(double size) {
    return CustomPaint(
      size: Size(size * 0.6, size * 0.6),
      painter: SolanaIconPainter(),
    );
  }
}

class BitcoinIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw Bitcoin symbol (₿) - more accurate representation
    final path = Path();
    
    // Main vertical line
    path.moveTo(size.width * 0.5, size.height * 0.1);
    path.lineTo(size.width * 0.5, size.height * 0.9);
    
    // Top horizontal line
    path.moveTo(size.width * 0.3, size.height * 0.25);
    path.lineTo(size.width * 0.7, size.height * 0.25);
    
    // Bottom horizontal line  
    path.moveTo(size.width * 0.3, size.height * 0.75);
    path.lineTo(size.width * 0.7, size.height * 0.75);
    
    // Draw the path with stroke instead of fill for better visibility
    final strokePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08;
    
    canvas.drawPath(path, strokePaint);
    
    // Add small circles at the ends for the Bitcoin symbol
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.25), 
      size.width * 0.06, 
      paint
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.25), 
      size.width * 0.06, 
      paint
    );
    canvas.drawCircle(
      Offset(size.width * 0.3, size.height * 0.75), 
      size.width * 0.06, 
      paint
    );
    canvas.drawCircle(
      Offset(size.width * 0.7, size.height * 0.75), 
      size.width * 0.06, 
      paint
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class EthereumIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    // Ethereum diamond shape
    path.moveTo(size.width * 0.5, size.height * 0.1);
    path.lineTo(size.width * 0.8, size.height * 0.4);
    path.lineTo(size.width * 0.5, size.height * 0.6);
    path.lineTo(size.width * 0.2, size.height * 0.4);
    path.close();

    // Bottom diamond
    path.moveTo(size.width * 0.5, size.height * 0.6);
    path.lineTo(size.width * 0.8, size.height * 0.9);
    path.lineTo(size.width * 0.5, size.height * 0.7);
    path.lineTo(size.width * 0.2, size.height * 0.9);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SolanaIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Solana S shape with horizontal bars
    final path = Path();
    
    // Top bar
    path.moveTo(size.width * 0.2, size.height * 0.3);
    path.lineTo(size.width * 0.8, size.height * 0.3);
    path.lineTo(size.width * 0.8, size.height * 0.4);
    path.lineTo(size.width * 0.2, size.height * 0.4);
    path.close();

    // Middle bar
    path.moveTo(size.width * 0.2, size.height * 0.5);
    path.lineTo(size.width * 0.8, size.height * 0.5);
    path.lineTo(size.width * 0.8, size.height * 0.6);
    path.lineTo(size.width * 0.2, size.height * 0.6);
    path.close();

    // Bottom bar
    path.moveTo(size.width * 0.2, size.height * 0.7);
    path.lineTo(size.width * 0.8, size.height * 0.7);
    path.lineTo(size.width * 0.8, size.height * 0.8);
    path.lineTo(size.width * 0.2, size.height * 0.8);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
