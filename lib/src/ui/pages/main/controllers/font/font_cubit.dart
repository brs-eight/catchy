import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'font_state.dart';

class FontCubit extends Cubit<FontState> {
  FontCubit() : super(const FontState(fontFamily: 'Courier New'));

  void setFontFamily(String fontFamily) {
    emit(state.copyWith(fontFamily: fontFamily));
  }
}
