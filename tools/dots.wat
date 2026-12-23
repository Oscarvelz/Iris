(module (memory (import "e" "m") 1)
  ;; out[k] = q . rows[k], k < n, 768 floats each; pointers in bytes
  (func (export "d") (param $q i32) (param $r i32) (param $n i32) (param $o i32)
    (local $i i32) (local $a v128) (local $b v128) (local $c v128) (local $d v128)
    (block $done (loop $rows
      (br_if $done (i32.eqz (local.get $n)))
      (local.set $a (v128.const f32x4 0 0 0 0)) (local.set $b (local.get $a)) (local.set $c (local.get $a)) (local.set $d (local.get $a)) (local.set $i (i32.const 0))
      (loop $dim
        (local.set $a (f32x4.add (local.get $a) (f32x4.mul (v128.load (i32.add (local.get $q) (local.get $i))) (v128.load (i32.add (local.get $r) (local.get $i))))))
        (local.set $b (f32x4.add (local.get $b) (f32x4.mul (v128.load offset=16 (i32.add (local.get $q) (local.get $i))) (v128.load offset=16 (i32.add (local.get $r) (local.get $i))))))
        (local.set $c (f32x4.add (local.get $c) (f32x4.mul (v128.load offset=32 (i32.add (local.get $q) (local.get $i))) (v128.load offset=32 (i32.add (local.get $r) (local.get $i))))))
        (local.set $d (f32x4.add (local.get $d) (f32x4.mul (v128.load offset=48 (i32.add (local.get $q) (local.get $i))) (v128.load offset=48 (i32.add (local.get $r) (local.get $i))))))
        (br_if $dim (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 64))) (i32.const 3072))))
      (local.set $a (f32x4.add (f32x4.add (local.get $a) (local.get $b)) (f32x4.add (local.get $c) (local.get $d))))
      (f32.store (local.get $o) (f32.add (f32.add (f32x4.extract_lane 0 (local.get $a)) (f32x4.extract_lane 1 (local.get $a))) (f32.add (f32x4.extract_lane 2 (local.get $a)) (f32x4.extract_lane 3 (local.get $a)))))
      (local.set $r (i32.add (local.get $r) (i32.const 3072))) (local.set $o (i32.add (local.get $o) (i32.const 4))) (local.set $n (i32.sub (local.get $n) (i32.const 1)))
      (br $rows)))))
