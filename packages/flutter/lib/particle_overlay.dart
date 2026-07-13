import 'dart:ffi' as ffi;
import 'dart:io';

// Dart structure mirroring the Rust Particle struct
final class ParticleStruct extends ffi.Struct {
  @ffi.Float()
  external double kind;
  @ffi.Float()
  external double x;
  @ffi.Float()
  external double y;
  @ffi.Float()
  external double a;
  @ffi.Float()
  external double b;
  @ffi.Float()
  external double rot;
  @ffi.Float()
  external double opacity;
  @ffi.Uint32()
  external int colorU32;
}

typedef InitEngineFunc = ffi.Void Function(ffi.Size count);
typedef InitEngine = void Function(int count);

typedef GetParticlesPtrFunc = ffi.Pointer<ParticleStruct> Function();
typedef GetParticlesPtr = ffi.Pointer<ParticleStruct> Function();

typedef GetParticleStrideFunc = ffi.Size Function();
typedef GetParticleStride = int Function();

typedef TickSimulationFunc = ffi.Size Function(ffi.Float dt);
typedef TickSimulation = int Function(double dt);

class ParticleOverlayEngine {
  late final ffi.DynamicLibrary _dylib;
  late final InitEngine initEngine;
  late final GetParticlesPtr getParticlesPtr;
  late final GetParticleStride getParticleStride;
  late final TickSimulation tickSimulation;

  ParticleOverlayEngine() {
    _dylib = _loadLibrary();
    
    initEngine = _dylib
        .lookup<ffi.NativeFunction<InitEngineFunc>>('init_engine')
        .asFunction();
        
    getParticlesPtr = _dylib
        .lookup<ffi.NativeFunction<GetParticlesPtrFunc>>('get_particles_ptr')
        .asFunction();

    getParticleStride = _dylib
        .lookup<ffi.NativeFunction<GetParticleStrideFunc>>('get_particle_stride')
        .asFunction();

    tickSimulation = _dylib
        .lookup<ffi.NativeFunction<TickSimulationFunc>>('tick_simulation')
        .asFunction();
  }

  ffi.DynamicLibrary _loadLibrary() {
    if (Platform.isAndroid) {
      return ffi.DynamicLibrary.open('libparticle_overlay.so');
    }
    if (Platform.isIOS || Platform.isMacOS) {
      return ffi.DynamicLibrary.process();
    }
    if (Platform.isWindows) {
      return ffi.DynamicLibrary.open('particle_overlay.dll');
    }
    if (Platform.isLinux) {
      return ffi.DynamicLibrary.open('libparticle_overlay.so');
    }
    throw UnsupportedError('Unsupported platform: ${Platform.operatingSystem}');
  }
}
