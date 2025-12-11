part of 'font_cubit.dart';

class FontState extends Equatable {
  final String fontFamily;

  const FontState({
    required this.fontFamily,
  });

  @override
  List<Object> get props => [fontFamily];

  FontState copyWith({
    String? fontFamily,
  }) {
    return FontState(
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}
