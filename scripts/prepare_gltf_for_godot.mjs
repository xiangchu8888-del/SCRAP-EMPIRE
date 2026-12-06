import { NodeIO } from '@gltf-transform/core';
import { EXTMeshoptCompression, KHRONOS_EXTENSIONS } from '@gltf-transform/extensions';
import { dequantize } from '@gltf-transform/functions';
import { MeshoptDecoder } from 'meshoptimizer';

const [input, output] = process.argv.slice(2);
if (!input || !output) {
  throw new Error('Usage: node prepare.mjs input.glb output.glb');
}

await MeshoptDecoder.ready;
const io = new NodeIO()
  .registerExtensions([...KHRONOS_EXTENSIONS, EXTMeshoptCompression])
  .registerDependencies({ 'meshopt.decoder': MeshoptDecoder });

const document = await io.read(input);
await document.transform(dequantize());

// Meshopt data has been decoded into ordinary buffer views by NodeIO.
// Remove the extension marker so Godot does not try to load a decoder plugin.
for (const extension of document.getRoot().listExtensionsUsed()) {
  if (extension.extensionName === 'EXT_meshopt_compression') {
    extension.dispose();
  }
}

const root = document.getRoot();
const unsupportedRequired = root.listExtensionsRequired()
  .map((extension) => extension.extensionName)
  .filter((name) => !['KHR_materials_pbrSpecularGlossiness', 'KHR_texture_basisu'].includes(name));
if (unsupportedRequired.length) {
  throw new Error(`Unconverted required glTF extensions before KTX2 conversion: ${unsupportedRequired.join(', ')}`);
}

await io.write(output, document);
console.log(`Converted ${input} -> ${output}`);
