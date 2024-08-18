// begin: set Quill config
import Quill from 'quill';

var DirectionAttribute = Quill.import('attributors/attribute/direction');
Quill.register(DirectionAttribute,true);

var AlignClass = Quill.import('attributors/class/align');
Quill.register(AlignClass,true);

var BackgroundClass = Quill.import('attributors/class/background');
Quill.register(BackgroundClass,true);

var ColorClass = Quill.import('attributors/class/color');
Quill.register(ColorClass,true);

var DirectionClass = Quill.import('attributors/class/direction');
Quill.register(DirectionClass,true);

var FontClass = Quill.import('attributors/class/font');
Quill.register(FontClass,true);

var SizeClass = Quill.import('attributors/class/size');
Quill.register(SizeClass,true);

var AlignStyle = Quill.import('attributors/style/align');
Quill.register(AlignStyle,true);

var BackgroundStyle = Quill.import('attributors/style/background');
Quill.register(BackgroundStyle,true);

var ColorStyle = Quill.import('attributors/style/color');
Quill.register(ColorStyle,true);

var DirectionStyle = Quill.import('attributors/style/direction');
Quill.register(DirectionStyle,true);

var FontStyle = Quill.import('attributors/style/font');
Quill.register(FontStyle,true);

var SizeStyle = Quill.import('attributors/style/size');
Quill.register(SizeStyle,true);

window.Quill = Quill;
// end: set Quill config
