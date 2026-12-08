; AI.exe SHA-256 dde66521798aae8c39ed4e7a3400f561fcecfff83619d1426b9e0cedf5819a90
; image base 0x00400000

;==============================================================================
; SET_MENACE_ACTION_EXECUTE 0x004103A0..0x004103E6
004103A0  0f b6 41 09                    movzx     eax, byte ptr [ecx + 9]
004103A4  f3 0f 10 41 0c                 movss     xmm0, dword ptr [ecx + 0xc]
004103A9  80 79 08 00                    cmp       byte ptr [ecx + 8], 0
004103AD  50                             push      eax
004103AE  51                             push      ecx
004103AF  8b 4c 24 0c                    mov       ecx, dword ptr [esp + 0xc]
004103B3  8b 89 d0 34 00 00              mov       ecx, dword ptr [ecx + 0x34d0]
004103B9  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
004103BE  74 13                          je        0x4103d3
004103C0  e8 0b 3f 2e 00                 call      0x6f42d0
004103C5  8b 54 24 08                    mov       edx, dword ptr [esp + 8]
004103C9  c7 42 04 09 00 00 00           mov       dword ptr [edx + 4], 9
004103D0  c2 14 00                       ret       0x14
004103D3  e8 48 41 2e 00                 call      0x6f4520
004103D8  8b 54 24 08                    mov       edx, dword ptr [esp + 8]
004103DC  c7 42 04 09 00 00 00           mov       dword ptr [edx + 4], 9
004103E3  c2 14 00                       ret       0x14

;==============================================================================
; SET_MENACE_ACTION_LOAD 0x004103F0..0x0041046C
004103F0  56                             push      esi
004103F1  57                             push      edi
004103F2  8b 7c 24 0c                    mov       edi, dword ptr [esp + 0xc]
004103F6  8b f1                          mov       esi, ecx
004103F8  68 44 ce 1b 01                 push      0x11bce44
004103FD  8b cf                          mov       ecx, edi
004103FF  e8 7c bf ff ff                 call      0x40c380
00410404  85 c0                          test      eax, eax
00410406  74 19                          je        0x410421
00410408  8b 40 04                       mov       eax, dword ptr [eax + 4]
0041040B  68 3c ce 1b 01                 push      0x11bce3c
00410410  50                             push      eax
00410411  e8 37 cc 65 00                 call      0xa6d04d
00410416  83 c4 08                       add       esp, 8
00410419  85 c0                          test      eax, eax
0041041B  0f 94 c0                       sete      al
0041041E  88 46 08                       mov       byte ptr [esi + 8], al
00410421  68 28 ce 1b 01                 push      0x11bce28
00410426  8b cf                          mov       ecx, edi
00410428  e8 53 bf ff ff                 call      0x40c380
0041042D  85 c0                          test      eax, eax
0041042F  74 19                          je        0x41044a
00410431  8b 40 04                       mov       eax, dword ptr [eax + 4]
00410434  68 3c ce 1b 01                 push      0x11bce3c
00410439  50                             push      eax
0041043A  e8 0e cc 65 00                 call      0xa6d04d
0041043F  83 c4 08                       add       esp, 8
00410442  85 c0                          test      eax, eax
00410444  0f 94 c1                       sete      cl
00410447  88 4e 09                       mov       byte ptr [esi + 9], cl
0041044A  68 14 ce 1b 01                 push      0x11bce14
0041044F  8b cf                          mov       ecx, edi
00410451  e8 2a bf ff ff                 call      0x40c380
00410456  85 c0                          test      eax, eax
00410458  74 0f                          je        0x410469
0041045A  8b 40 04                       mov       eax, dword ptr [eax + 4]
0041045D  50                             push      eax
0041045E  e8 aa c0 65 00                 call      0xa6c50d
00410463  d9 5e 0c                       fstp      dword ptr [esi + 0xc]
00410466  83 c4 04                       add       esp, 4
00410469  5f                             pop       edi
0041046A  5e                             pop       esi

;==============================================================================
; MENACE_SET_AGGRESSIVE 0x006F42D0..0x006F4511
006F42D0  51                             push      ecx
006F42D1  53                             push      ebx
006F42D2  56                             push      esi
006F42D3  57                             push      edi
006F42D4  8b f9                          mov       edi, ecx
006F42D6  bb 01 00 00 00                 mov       ebx, 1
006F42DB  39 9f e4 01 00 00              cmp       dword ptr [edi + 0x1e4], ebx
006F42E1  74 3c                          je        0x6f431f
006F42E3  8b 8f d0 01 00 00              mov       ecx, dword ptr [edi + 0x1d0]
006F42E9  89 9f e4 01 00 00              mov       dword ptr [edi + 0x1e4], ebx
006F42EF  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006F42F4  8b b0 84 00 00 00              mov       esi, dword ptr [eax + 0x84]
006F42FA  8d 54 24 0c                    lea       edx, [esp + 0xc]
006F42FE  52                             push      edx
006F42FF  e8 dc 1e 08 00                 call      0x7761e0
006F4304  8b 00                          mov       eax, dword ptr [eax]
006F4306  50                             push      eax
006F4307  8b ce                          mov       ecx, esi
006F4309  e8 42 ea fe ff                 call      0x6e2d50
006F430E  0f b6 8f f5 01 00 00           movzx     ecx, byte ptr [edi + 0x1f5]
006F4315  3b c8                          cmp       ecx, eax
006F4317  72 06                          jb        0x6f431f
006F4319  88 9f f4 01 00 00              mov       byte ptr [edi + 0x1f4], bl
006F431F  f3 0f 10 05 34 ed 1b 01        movss     xmm0, dword ptr [0x11bed34]
006F4327  0f 2f 44 24 14                 comiss    xmm0, dword ptr [esp + 0x14]
006F432C  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F4332  8b 8f d0 01 00 00              mov       ecx, dword ptr [edi + 0x1d0]
006F4338  8b b2 84 00 00 00              mov       esi, dword ptr [edx + 0x84]
006F433E  76 7b                          jbe       0x6f43bb
006F4340  8d 44 24 0c                    lea       eax, [esp + 0xc]
006F4344  50                             push      eax
006F4345  e8 96 1e 08 00                 call      0x7761e0
006F434A  8b 08                          mov       ecx, dword ptr [eax]
006F434C  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F4352  8b 82 88 00 00 00              mov       eax, dword ptr [edx + 0x88]
006F4358  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006F435B  8b 40 08                       mov       eax, dword ptr [eax + 8]
006F435E  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006F4361  8b 46 08                       mov       eax, dword ptr [esi + 8]
006F4364  8b 0c 88                       mov       ecx, dword ptr [eax + ecx*4]
006F4367  f3 0f 10 42 04                 movss     xmm0, dword ptr [edx + 4]
006F436C  f3 0f 58 41 04                 addss     xmm0, dword ptr [ecx + 4]
006F4371  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006F4379  0f 2f c8                       comiss    xmm1, xmm0
006F437C  76 03                          jbe       0x6f4381
006F437E  0f 28 c1                       movaps    xmm0, xmm1
006F4381  8b 97 9c 01 00 00              mov       edx, dword ptr [edi + 0x19c]
006F4387  f3 0f 10 4c 24 14              movss     xmm1, dword ptr [esp + 0x14]
006F438D  8b 42 14                       mov       eax, dword ptr [edx + 0x14]
006F4390  8d 8f 9c 01 00 00              lea       ecx, [edi + 0x19c]
006F4396  6a 00                          push      0
006F4398  83 ec 08                       sub       esp, 8
006F439B  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006F43A1  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F43A6  ff d0                          call      eax
006F43A8  8b 97 bc 01 00 00              mov       edx, dword ptr [edi + 0x1bc]
006F43AE  8b 42 1c                       mov       eax, dword ptr [edx + 0x1c]
006F43B1  8d 8f bc 01 00 00              lea       ecx, [edi + 0x1bc]
006F43B7  ff d0                          call      eax
006F43B9  eb 6b                          jmp       0x6f4426
006F43BB  8d 44 24 14                    lea       eax, [esp + 0x14]
006F43BF  50                             push      eax
006F43C0  e8 1b 1e 08 00                 call      0x7761e0
006F43C5  8b 08                          mov       ecx, dword ptr [eax]
006F43C7  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F43CD  8b 82 88 00 00 00              mov       eax, dword ptr [edx + 0x88]
006F43D3  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006F43D6  8b 40 08                       mov       eax, dword ptr [eax + 8]
006F43D9  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006F43DC  8b 46 08                       mov       eax, dword ptr [esi + 8]
006F43DF  8b 0c 88                       mov       ecx, dword ptr [eax + ecx*4]
006F43E2  f3 0f 10 42 04                 movss     xmm0, dword ptr [edx + 4]
006F43E7  f3 0f 58 41 04                 addss     xmm0, dword ptr [ecx + 4]
006F43EC  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006F43F4  0f 2f c8                       comiss    xmm1, xmm0
006F43F7  76 03                          jbe       0x6f43fc
006F43F9  0f 28 c1                       movaps    xmm0, xmm1
006F43FC  8b 97 9c 01 00 00              mov       edx, dword ptr [edi + 0x19c]
006F4402  8b 42 18                       mov       eax, dword ptr [edx + 0x18]
006F4405  8d 8f 9c 01 00 00              lea       ecx, [edi + 0x19c]
006F440B  51                             push      ecx
006F440C  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F4411  ff d0                          call      eax
006F4413  8b 97 bc 01 00 00              mov       edx, dword ptr [edi + 0x1bc]
006F4419  8b 42 08                       mov       eax, dword ptr [edx + 8]
006F441C  8d 8f bc 01 00 00              lea       ecx, [edi + 0x1bc]
006F4422  6a 00                          push      0
006F4424  ff d0                          call      eax
006F4426  80 7c 24 18 00                 cmp       byte ptr [esp + 0x18], 0
006F442B  0f 84 ba 00 00 00              je        0x6f44eb
006F4431  8b b7 e0 01 00 00              mov       esi, dword ptr [edi + 0x1e0]
006F4437  8b 4e 7c                       mov       ecx, dword ptr [esi + 0x7c]
006F443A  f3 0f 10 05 80 b2 1b 01        movss     xmm0, dword ptr [0x11bb280]
006F4442  0f 57 c9                       xorps     xmm1, xmm1
006F4445  f3 0f 11 46 64                 movss     dword ptr [esi + 0x64], xmm0
006F444A  d9 44 8e 04                    fld       dword ptr [esi + ecx*4 + 4]
006F444E  d9 5e 68                       fstp      dword ptr [esi + 0x68]
006F4451  f3 0f 11 4e 6c                 movss     dword ptr [esi + 0x6c], xmm1
006F4456  c6 46 78 00                    mov       byte ptr [esi + 0x78], 0
006F445A  f3 0f 11 46 34                 movss     dword ptr [esi + 0x34], xmm0
006F445F  f3 0f 11 46 4c                 movss     dword ptr [esi + 0x4c], xmm0
006F4464  f3 0f 11 46 38                 movss     dword ptr [esi + 0x38], xmm0
006F4469  f3 0f 11 46 50                 movss     dword ptr [esi + 0x50], xmm0
006F446E  f3 0f 11 46 3c                 movss     dword ptr [esi + 0x3c], xmm0
006F4473  f3 0f 11 46 54                 movss     dword ptr [esi + 0x54], xmm0
006F4478  f3 0f 11 46 40                 movss     dword ptr [esi + 0x40], xmm0
006F447D  f3 0f 11 46 58                 movss     dword ptr [esi + 0x58], xmm0
006F4482  f3 0f 11 46 44                 movss     dword ptr [esi + 0x44], xmm0
006F4487  f3 0f 11 46 5c                 movss     dword ptr [esi + 0x5c], xmm0
006F448C  f3 0f 11 46 48                 movss     dword ptr [esi + 0x48], xmm0
006F4491  f3 0f 11 46 60                 movss     dword ptr [esi + 0x60], xmm0
006F4496  8b 46 7c                       mov       eax, dword ptr [esi + 0x7c]
006F4499  8b 4e 74                       mov       ecx, dword ptr [esi + 0x74]
006F449C  55                             push      ebp
006F449D  3b c8                          cmp       ecx, eax
006F449F  74 0d                          je        0x6f44ae
006F44A1  8b 16                          mov       edx, dword ptr [esi]
006F44A3  89 46 74                       mov       dword ptr [esi + 0x74], eax
006F44A6  8b 42 0c                       mov       eax, dword ptr [edx + 0xc]
006F44A9  51                             push      ecx
006F44AA  8b ce                          mov       ecx, esi
006F44AC  ff d0                          call      eax
006F44AE  33 c0                          xor       eax, eax
006F44B0  8d 4e 4c                       lea       ecx, [esi + 0x4c]
006F44B3  5d                             pop       ebp
006F44B4  eb 0a                          jmp       0x6f44c0
006F44B6  8d a4 24 00 00 00 00           lea       esp, [esp]
006F44BD  8d 49 00                       lea       ecx, [ecx]
006F44C0  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006F44C8  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006F44CC  f3 0f 11 01                    movss     dword ptr [ecx], xmm0
006F44D0  03 c3                          add       eax, ebx
006F44D2  83 c1 04                       add       ecx, 4
006F44D5  3b 46 74                       cmp       eax, dword ptr [esi + 0x74]
006F44D8  76 e6                          jbe       0x6f44c0
006F44DA  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006F44E2  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006F44E6  f3 0f 11 46 64                 movss     dword ptr [esi + 0x64], xmm0
006F44EB  8b 97 ac 01 00 00              mov       edx, dword ptr [edi + 0x1ac]
006F44F1  8b 42 1c                       mov       eax, dword ptr [edx + 0x1c]
006F44F4  8d 8f ac 01 00 00              lea       ecx, [edi + 0x1ac]
006F44FA  ff d0                          call      eax
006F44FC  53                             push      ebx
006F44FD  8b cf                          mov       ecx, edi
006F44FF  88 9f f2 01 00 00              mov       byte ptr [edi + 0x1f2], bl
006F4505  e8 b6 a4 fd ff                 call      0x6ce9c0
006F450A  5f                             pop       edi
006F450B  5e                             pop       esi
006F450C  5b                             pop       ebx
006F450D  59                             pop       ecx
006F450E  c2 08 00                       ret       8

;==============================================================================
; MENACE_SET_NORMAL 0x006F4520..0x006F4712
006F4520  51                             push      ecx
006F4521  56                             push      esi
006F4522  57                             push      edi
006F4523  8b f9                          mov       edi, ecx
006F4525  83 bf e4 01 00 00 00           cmp       dword ptr [edi + 0x1e4], 0
006F452C  74 0a                          je        0x6f4538
006F452E  c7 87 e4 01 00 00 00 00 00 00  mov       dword ptr [edi + 0x1e4], 0
006F4538  f3 0f 10 05 34 ed 1b 01        movss     xmm0, dword ptr [0x11bed34]
006F4540  0f 2f 44 24 10                 comiss    xmm0, dword ptr [esp + 0x10]
006F4545  8b 8f d0 01 00 00              mov       ecx, dword ptr [edi + 0x1d0]
006F454B  76 72                          jbe       0x6f45bf
006F454D  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006F4552  8b b0 84 00 00 00              mov       esi, dword ptr [eax + 0x84]
006F4558  8d 54 24 08                    lea       edx, [esp + 8]
006F455C  52                             push      edx
006F455D  e8 7e 1c 08 00                 call      0x7761e0
006F4562  8b 08                          mov       ecx, dword ptr [eax]
006F4564  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006F4569  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006F456F  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006F4572  8b 40 08                       mov       eax, dword ptr [eax + 8]
006F4575  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006F4578  8b 46 08                       mov       eax, dword ptr [esi + 8]
006F457B  8b 0c 88                       mov       ecx, dword ptr [eax + ecx*4]
006F457E  f3 0f 10 02                    movss     xmm0, dword ptr [edx]
006F4582  f3 0f 58 01                    addss     xmm0, dword ptr [ecx]
006F4586  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006F458E  0f 2f c8                       comiss    xmm1, xmm0
006F4591  76 03                          jbe       0x6f4596
006F4593  0f 28 c1                       movaps    xmm0, xmm1
006F4596  8b 97 9c 01 00 00              mov       edx, dword ptr [edi + 0x19c]
006F459C  f3 0f 10 4c 24 10              movss     xmm1, dword ptr [esp + 0x10]
006F45A2  8b 42 14                       mov       eax, dword ptr [edx + 0x14]
006F45A5  8d 8f 9c 01 00 00              lea       ecx, [edi + 0x19c]
006F45AB  6a 00                          push      0
006F45AD  83 ec 08                       sub       esp, 8
006F45B0  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006F45B6  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F45BB  ff d0                          call      eax
006F45BD  eb 62                          jmp       0x6f4621
006F45BF  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F45C5  8b b2 84 00 00 00              mov       esi, dword ptr [edx + 0x84]
006F45CB  8d 44 24 10                    lea       eax, [esp + 0x10]
006F45CF  50                             push      eax
006F45D0  e8 0b 1c 08 00                 call      0x7761e0
006F45D5  8b 08                          mov       ecx, dword ptr [eax]
006F45D7  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F45DD  8b 82 88 00 00 00              mov       eax, dword ptr [edx + 0x88]
006F45E3  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006F45E6  8b 40 08                       mov       eax, dword ptr [eax + 8]
006F45E9  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006F45EC  8b 46 08                       mov       eax, dword ptr [esi + 8]
006F45EF  8b 0c 88                       mov       ecx, dword ptr [eax + ecx*4]
006F45F2  f3 0f 10 02                    movss     xmm0, dword ptr [edx]
006F45F6  f3 0f 58 01                    addss     xmm0, dword ptr [ecx]
006F45FA  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006F4602  0f 2f c8                       comiss    xmm1, xmm0
006F4605  76 03                          jbe       0x6f460a
006F4607  0f 28 c1                       movaps    xmm0, xmm1
006F460A  8b 97 9c 01 00 00              mov       edx, dword ptr [edi + 0x19c]
006F4610  8b 42 18                       mov       eax, dword ptr [edx + 0x18]
006F4613  8d 8f 9c 01 00 00              lea       ecx, [edi + 0x19c]
006F4619  51                             push      ecx
006F461A  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F461F  ff d0                          call      eax
006F4621  80 7c 24 14 00                 cmp       byte ptr [esp + 0x14], 0
006F4626  0f 84 ae 00 00 00              je        0x6f46da
006F462C  8b b7 e0 01 00 00              mov       esi, dword ptr [edi + 0x1e0]
006F4632  8b 4e 7c                       mov       ecx, dword ptr [esi + 0x7c]
006F4635  f3 0f 10 05 80 b2 1b 01        movss     xmm0, dword ptr [0x11bb280]
006F463D  0f 57 c9                       xorps     xmm1, xmm1
006F4640  f3 0f 11 46 64                 movss     dword ptr [esi + 0x64], xmm0
006F4645  d9 44 8e 04                    fld       dword ptr [esi + ecx*4 + 4]
006F4649  d9 5e 68                       fstp      dword ptr [esi + 0x68]
006F464C  f3 0f 11 4e 6c                 movss     dword ptr [esi + 0x6c], xmm1
006F4651  c6 46 78 00                    mov       byte ptr [esi + 0x78], 0
006F4655  f3 0f 11 46 34                 movss     dword ptr [esi + 0x34], xmm0
006F465A  f3 0f 11 46 4c                 movss     dword ptr [esi + 0x4c], xmm0
006F465F  f3 0f 11 46 38                 movss     dword ptr [esi + 0x38], xmm0
006F4664  f3 0f 11 46 50                 movss     dword ptr [esi + 0x50], xmm0
006F4669  f3 0f 11 46 3c                 movss     dword ptr [esi + 0x3c], xmm0
006F466E  f3 0f 11 46 54                 movss     dword ptr [esi + 0x54], xmm0
006F4673  f3 0f 11 46 40                 movss     dword ptr [esi + 0x40], xmm0
006F4678  f3 0f 11 46 58                 movss     dword ptr [esi + 0x58], xmm0
006F467D  f3 0f 11 46 44                 movss     dword ptr [esi + 0x44], xmm0
006F4682  f3 0f 11 46 5c                 movss     dword ptr [esi + 0x5c], xmm0
006F4687  f3 0f 11 46 48                 movss     dword ptr [esi + 0x48], xmm0
006F468C  f3 0f 11 46 60                 movss     dword ptr [esi + 0x60], xmm0
006F4691  8b 46 7c                       mov       eax, dword ptr [esi + 0x7c]
006F4694  8b 4e 74                       mov       ecx, dword ptr [esi + 0x74]
006F4697  55                             push      ebp
006F4698  3b c8                          cmp       ecx, eax
006F469A  74 0d                          je        0x6f46a9
006F469C  8b 16                          mov       edx, dword ptr [esi]
006F469E  89 46 74                       mov       dword ptr [esi + 0x74], eax
006F46A1  8b 42 0c                       mov       eax, dword ptr [edx + 0xc]
006F46A4  51                             push      ecx
006F46A5  8b ce                          mov       ecx, esi
006F46A7  ff d0                          call      eax
006F46A9  33 c0                          xor       eax, eax
006F46AB  8d 4e 4c                       lea       ecx, [esi + 0x4c]
006F46AE  5d                             pop       ebp
006F46AF  90                             nop
006F46B0  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006F46B8  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006F46BC  f3 0f 11 01                    movss     dword ptr [ecx], xmm0
006F46C0  40                             inc       eax
006F46C1  83 c1 04                       add       ecx, 4
006F46C4  3b 46 74                       cmp       eax, dword ptr [esi + 0x74]
006F46C7  76 e7                          jbe       0x6f46b0
006F46C9  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006F46D1  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006F46D5  f3 0f 11 46 64                 movss     dword ptr [esi + 0x64], xmm0
006F46DA  8b 97 bc 01 00 00              mov       edx, dword ptr [edi + 0x1bc]
006F46E0  8b 42 1c                       mov       eax, dword ptr [edx + 0x1c]
006F46E3  8d 8f bc 01 00 00              lea       ecx, [edi + 0x1bc]
006F46E9  ff d0                          call      eax
006F46EB  8b 97 ac 01 00 00              mov       edx, dword ptr [edi + 0x1ac]
006F46F1  8b 42 1c                       mov       eax, dword ptr [edx + 0x1c]
006F46F4  8d 8f ac 01 00 00              lea       ecx, [edi + 0x1ac]
006F46FA  ff d0                          call      eax
006F46FC  6a 01                          push      1
006F46FE  8b cf                          mov       ecx, edi
006F4700  c6 87 f2 01 00 00 01           mov       byte ptr [edi + 0x1f2], 1
006F4707  e8 b4 a2 fd ff                 call      0x6ce9c0
006F470C  5f                             pop       edi
006F470D  5e                             pop       esi
006F470E  59                             pop       ecx
006F470F  c2 08 00                       ret       8

;==============================================================================
; MENACE_ADVANCE_AND_COMPLETE 0x006F4720..0x006F485B
006F4720  51                             push      ecx
006F4721  56                             push      esi
006F4722  8b f1                          mov       esi, ecx
006F4724  8b 86 e0 01 00 00              mov       eax, dword ptr [esi + 0x1e0]
006F472A  80 78 79 00                    cmp       byte ptr [eax + 0x79], 0
006F472E  75 08                          jne       0x6f4738
006F4730  f3 0f 10 44 24 0c              movss     xmm0, dword ptr [esp + 0xc]
006F4736  eb 03                          jmp       0x6f473b
006F4738  0f 57 c0                       xorps     xmm0, xmm0
006F473B  f3 0f 10 48 6c                 movss     xmm1, dword ptr [eax + 0x6c]
006F4740  f3 0f 58 c8                    addss     xmm1, xmm0
006F4744  f3 0f 11 48 6c                 movss     dword ptr [eax + 0x6c], xmm1
006F4749  8b 86 e0 01 00 00              mov       eax, dword ptr [esi + 0x1e0]
006F474F  83 78 74 03                    cmp       dword ptr [eax + 0x74], 3
006F4753  0f 8c fd 00 00 00              jl        0x6f4856
006F4759  8b 96 bc 01 00 00              mov       edx, dword ptr [esi + 0x1bc]
006F475F  8b 42 1c                       mov       eax, dword ptr [edx + 0x1c]
006F4762  8d 8e bc 01 00 00              lea       ecx, [esi + 0x1bc]
006F4768  ff d0                          call      eax
006F476A  83 be e4 01 00 00 01           cmp       dword ptr [esi + 0x1e4], 1
006F4771  0f 85 df 00 00 00              jne       0x6f4856
006F4777  fe 86 f5 01 00 00              inc       byte ptr [esi + 0x1f5]
006F477D  55                             push      ebp
006F477E  57                             push      edi
006F477F  8d 8e 9c 01 00 00              lea       ecx, [esi + 0x19c]
006F4785  e8 36 11 fe ff                 call      0x6d58c0
006F478A  d9 5c 24 14                    fstp      dword ptr [esp + 0x14]
006F478E  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006F4794  c7 86 e4 01 00 00 00 00 00 00  mov       dword ptr [esi + 0x1e4], 0
006F479E  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F47A4  8b aa 84 00 00 00              mov       ebp, dword ptr [edx + 0x84]
006F47AA  8d 44 24 0c                    lea       eax, [esp + 0xc]
006F47AE  50                             push      eax
006F47AF  e8 2c 1a 08 00                 call      0x7761e0
006F47B4  8b 08                          mov       ecx, dword ptr [eax]
006F47B6  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006F47BC  8b 82 88 00 00 00              mov       eax, dword ptr [edx + 0x88]
006F47C2  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006F47C5  8b 40 08                       mov       eax, dword ptr [eax + 8]
006F47C8  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006F47CB  8b 45 08                       mov       eax, dword ptr [ebp + 8]
006F47CE  8b 0c 88                       mov       ecx, dword ptr [eax + ecx*4]
006F47D1  f3 0f 10 02                    movss     xmm0, dword ptr [edx]
006F47D5  f3 0f 58 01                    addss     xmm0, dword ptr [ecx]
006F47D9  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006F47E1  0f 2f c8                       comiss    xmm1, xmm0
006F47E4  76 03                          jbe       0x6f47e9
006F47E6  0f 28 c1                       movaps    xmm0, xmm1
006F47E9  8b 96 9c 01 00 00              mov       edx, dword ptr [esi + 0x19c]
006F47EF  8b 42 0c                       mov       eax, dword ptr [edx + 0xc]
006F47F2  6a 00                          push      0
006F47F4  51                             push      ecx
006F47F5  8d 8e 9c 01 00 00              lea       ecx, [esi + 0x19c]
006F47FB  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F4800  ff d0                          call      eax
006F4802  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006F4808  8b 91 d8 34 00 00              mov       edx, dword ptr [ecx + 0x34d8]
006F480E  80 7a 64 00                    cmp       byte ptr [edx + 0x64], 0
006F4812  76 30                          jbe       0x6f4844
006F4814  f3 0f 10 05 84 c0 1b 01        movss     xmm0, dword ptr [0x11bc084]
006F481C  0f 2f 44 24 14                 comiss    xmm0, dword ptr [esp + 0x14]
006F4821  76 21                          jbe       0x6f4844
006F4823  8b 86 9c 01 00 00              mov       eax, dword ptr [esi + 0x19c]
006F4829  f3 0f 10 05 34 6e 23 01        movss     xmm0, dword ptr [0x1236e34]
006F4831  8b 50 10                       mov       edx, dword ptr [eax + 0x10]
006F4834  6a 00                          push      0
006F4836  51                             push      ecx
006F4837  8d 8e 9c 01 00 00              lea       ecx, [esi + 0x19c]
006F483D  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006F4842  ff d2                          call      edx
006F4844  6a 01                          push      1
006F4846  8b ce                          mov       ecx, esi
006F4848  c6 86 f2 01 00 00 01           mov       byte ptr [esi + 0x1f2], 1
006F484F  e8 6c a1 fd ff                 call      0x6ce9c0
006F4854  5f                             pop       edi
006F4855  5d                             pop       ebp
006F4856  5e                             pop       esi
006F4857  59                             pop       ecx
006F4858  c2 04 00                       ret       4

;==============================================================================
; MENACE_FIXED_UPDATE 0x006FBEB0..0x006FC3F0
006FBEB0  83 ec 1c                       sub       esp, 0x1c
006FBEB3  53                             push      ebx
006FBEB4  56                             push      esi
006FBEB5  8b f1                          mov       esi, ecx
006FBEB7  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FBEBD  57                             push      edi
006FBEBE  e8 3d e4 07 00                 call      0x77a300
006FBEC3  84 c0                          test      al, al
006FBEC5  0f 85 08 02 00 00              jne       0x6fc0d3
006FBECB  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FBED1  8b 81 d8 34 00 00              mov       eax, dword ptr [ecx + 0x34d8]
006FBED7  80 b8 85 00 00 00 00           cmp       byte ptr [eax + 0x85], 0
006FBEDE  77 10                          ja        0x6fbef0
006FBEE0  80 78 63 00                    cmp       byte ptr [eax + 0x63], 0
006FBEE4  77 0a                          ja        0x6fbef0
006FBEE6  80 78 64 00                    cmp       byte ptr [eax + 0x64], 0
006FBEEA  0f 86 e3 01 00 00              jbe       0x6fc0d3
006FBEF0  8b 89 a8 34 00 00              mov       ecx, dword ptr [ecx + 0x34a8]
006FBEF6  8b 79 10                       mov       edi, dword ptr [ecx + 0x10]
006FBEF9  85 ff                          test      edi, edi
006FBEFB  0f 84 d2 01 00 00              je        0x6fc0d3
006FBF01  8b 87 2c 04 00 00              mov       eax, dword ptr [edi + 0x42c]
006FBF07  85 c0                          test      eax, eax
006FBF09  0f 84 c4 01 00 00              je        0x6fc0d3
006FBF0F  80 3d 8c 0c 6f 01 00           cmp       byte ptr [0x16f0c8c], 0
006FBF16  0f 84 b7 01 00 00              je        0x6fc0d3
006FBF1C  50                             push      eax
006FBF1D  e8 de 7b 08 00                 call      0x783b00
006FBF22  8b 87 2c 04 00 00              mov       eax, dword ptr [edi + 0x42c]
006FBF28  50                             push      eax
006FBF29  e8 d2 7b 08 00                 call      0x783b00
006FBF2E  8b 8f 30 04 00 00              mov       ecx, dword ptr [edi + 0x430]
006FBF34  83 c4 08                       add       esp, 8
006FBF37  3b 08                          cmp       ecx, dword ptr [eax]
006FBF39  0f 94 c0                       sete      al
006FBF3C  84 c0                          test      al, al
006FBF3E  0f 84 8f 01 00 00              je        0x6fc0d3
006FBF44  8b 96 d0 01 00 00              mov       edx, dword ptr [esi + 0x1d0]
006FBF4A  8b 8a a8 34 00 00              mov       ecx, dword ptr [edx + 0x34a8]
006FBF50  e8 7b e4 d0 ff                 call      0x40a3d0
006FBF55  8b f8                          mov       edi, eax
006FBF57  85 ff                          test      edi, edi
006FBF59  0f 84 74 01 00 00              je        0x6fc0d3
006FBF5F  8b 87 1c 03 00 00              mov       eax, dword ptr [edi + 0x31c]
006FBF65  85 c0                          test      eax, eax
006FBF67  0f 84 66 01 00 00              je        0x6fc0d3
006FBF6D  80 78 48 00                    cmp       byte ptr [eax + 0x48], 0
006FBF71  0f 84 5c 01 00 00              je        0x6fc0d3
006FBF77  0f 57 c0                       xorps     xmm0, xmm0
006FBF7A  8d 44 24 0c                    lea       eax, [esp + 0xc]
006FBF7E  50                             push      eax
006FBF7F  57                             push      edi
006FBF80  8b ce                          mov       ecx, esi
006FBF82  f3 0f 11 44 24 14              movss     dword ptr [esp + 0x14], xmm0
006FBF88  e8 73 2c fd ff                 call      0x6cec00
006FBF8D  84 c0                          test      al, al
006FBF8F  0f 84 e4 00 00 00              je        0x6fc079
006FBF95  57                             push      edi
006FBF96  8b ce                          mov       ecx, esi
006FBF98  e8 d3 2c fd ff                 call      0x6cec70
006FBF9D  80 be f3 01 00 00 00           cmp       byte ptr [esi + 0x1f3], 0
006FBFA4  8a d8                          mov       bl, al
006FBFA6  75 08                          jne       0x6fbfb0
006FBFA8  84 db                          test      bl, bl
006FBFAA  0f 84 23 01 00 00              je        0x6fc0d3
006FBFB0  8b ce                          mov       ecx, esi
006FBFB2  e8 e9 2f fd ff                 call      0x6cefa0
006FBFB7  84 c0                          test      al, al
006FBFB9  0f 84 8c 00 00 00              je        0x6fc04b
006FBFBF  08 9e f3 01 00 00              or        byte ptr [esi + 0x1f3], bl
006FBFC5  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006FBFCD  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006FBFD1  57                             push      edi
006FBFD2  8b ce                          mov       ecx, esi
006FBFD4  f3 0f 11 86 ec 01 00 00        movss     dword ptr [esi + 0x1ec], xmm0
006FBFDC  e8 1f ab fd ff                 call      0x6d6b00
006FBFE1  d9 e8                          fld1
006FBFE3  d8 64 24 0c                    fsub      dword ptr [esp + 0xc]
006FBFE7  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006FBFED  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FBFF3  8b 9a 84 00 00 00              mov       ebx, dword ptr [edx + 0x84]
006FBFF9  8d 44 24 14                    lea       eax, [esp + 0x14]
006FBFFD  d9 5c 24 0c                    fstp      dword ptr [esp + 0xc]
006FC001  50                             push      eax
006FC002  dd 05 c0 10 64 01              fld       qword ptr [0x16410c0]
006FC008  d9 5c 24 14                    fstp      dword ptr [esp + 0x14]
006FC00C  e8 cf a1 07 00                 call      0x7761e0
006FC011  8b 08                          mov       ecx, dword ptr [eax]
006FC013  51                             push      ecx
006FC014  8b cb                          mov       ecx, ebx
006FC016  e8 a5 6d fe ff                 call      0x6e2dc0
006FC01B  d9 e8                          fld1
006FC01D  de f1                          fdivrp    st(1)
006FC01F  51                             push      ecx
006FC020  8b ce                          mov       ecx, esi
006FC022  d8 4c 24 14                    fmul      dword ptr [esp + 0x14]
006FC026  d8 4c 24 10                    fmul      dword ptr [esp + 0x10]
006FC02A  d9 5c 24 14                    fstp      dword ptr [esp + 0x14]
006FC02E  f3 0f 10 44 24 14              movss     xmm0, dword ptr [esp + 0x14]
006FC034  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006FC039  e8 e2 86 ff ff                 call      0x6f4720
006FC03E  57                             push      edi
006FC03F  8b ce                          mov       ecx, esi
006FC041  e8 3a 30 fd ff                 call      0x6cf080
006FC046  e9 88 00 00 00                 jmp       0x6fc0d3
006FC04B  f2 0f 10 05 a8 10 64 01        movsd     xmm0, qword ptr [0x16410a8]
006FC053  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006FC057  f3 0f 5c 86 ec 01 00 00        subss     xmm0, dword ptr [esi + 0x1ec]
006FC05F  0f 2f 05 e8 bc 1b 01           comiss    xmm0, dword ptr [0x11bbce8]
006FC066  76 07                          jbe       0x6fc06f
006FC068  c6 86 f3 01 00 00 00           mov       byte ptr [esi + 0x1f3], 0
006FC06F  57                             push      edi
006FC070  8b ce                          mov       ecx, esi
006FC072  e8 09 30 fd ff                 call      0x6cf080
006FC077  eb 5a                          jmp       0x6fc0d3
006FC079  8b 86 dc 01 00 00              mov       eax, dword ptr [esi + 0x1dc]
006FC07F  f2 0f 10 0d a8 10 64 01        movsd     xmm1, qword ptr [0x16410a8]
006FC087  8d 50 01                       lea       edx, [eax + 1]
006FC08A  c1 e2 06                       shl       edx, 6
006FC08D  f3 0f 10 04 32                 movss     xmm0, dword ptr [edx + esi]
006FC092  66 0f 5a c9                    cvtpd2ps  xmm1, xmm1
006FC096  0f 2f c8                       comiss    xmm1, xmm0
006FC099  76 38                          jbe       0x6fc0d3
006FC09B  0f 2f 05 04 fd 48 01           comiss    xmm0, dword ptr [0x148fd04]
006FC0A2  76 2f                          jbe       0x6fc0d3
006FC0A4  40                             inc       eax
006FC0A5  c6 86 f3 01 00 00 00           mov       byte ptr [esi + 0x1f3], 0
006FC0AC  89 86 dc 01 00 00              mov       dword ptr [esi + 0x1dc], eax
006FC0B2  83 f8 06                       cmp       eax, 6
006FC0B5  72 0a                          jb        0x6fc0c1
006FC0B7  c7 86 dc 01 00 00 00 00 00 00  mov       dword ptr [esi + 0x1dc], 0
006FC0C1  8b 86 dc 01 00 00              mov       eax, dword ptr [esi + 0x1dc]
006FC0C7  c1 e0 06                       shl       eax, 6
006FC0CA  8d 4c 30 10                    lea       ecx, [eax + esi + 0x10]
006FC0CE  e8 8d a0 fc ff                 call      0x6c6160
006FC0D3  8b 8e e0 01 00 00              mov       ecx, dword ptr [esi + 0x1e0]
006FC0D9  8b 11                          mov       edx, dword ptr [ecx]
006FC0DB  f2 0f 10 05 c0 10 64 01        movsd     xmm0, qword ptr [0x16410c0]
006FC0E3  8b 42 08                       mov       eax, dword ptr [edx + 8]
006FC0E6  51                             push      ecx
006FC0E7  66 0f 5a c0                    cvtpd2ps  xmm0, xmm0
006FC0EB  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006FC0F0  ff d0                          call      eax
006FC0F2  80 be f1 01 00 00 00           cmp       byte ptr [esi + 0x1f1], 0
006FC0F9  0f 85 ea 02 00 00              jne       0x6fc3e9
006FC0FF  f3 0f 10 86 b8 01 00 00        movss     xmm0, dword ptr [esi + 0x1b8]
006FC107  f3 0f 10 0d 80 b2 1b 01        movss     xmm1, dword ptr [0x11bb280]
006FC10F  f2 0f 10 15 a8 10 64 01        movsd     xmm2, qword ptr [0x16410a8]
006FC117  0f 2e c1                       ucomiss   xmm0, xmm1
006FC11A  9f                             lahf
006FC11B  f6 c4 44                       test      ah, 0x44
006FC11E  7a 15                          jp        0x6fc135
006FC120  0f 57 c0                       xorps     xmm0, xmm0
006FC123  66 0f 5a c2                    cvtpd2ps  xmm0, xmm2
006FC127  0f 2f 86 b0 01 00 00           comiss    xmm0, dword ptr [esi + 0x1b0]
006FC12E  73 12                          jae       0x6fc142
006FC130  e9 95 00 00 00                 jmp       0x6fc1ca
006FC135  0f 2f 86 b0 01 00 00           comiss    xmm0, dword ptr [esi + 0x1b0]
006FC13C  0f 82 88 00 00 00              jb        0x6fc1ca
006FC142  f3 0f 10 86 d8 01 00 00        movss     xmm0, dword ptr [esi + 0x1d8]
006FC14A  0f 2f 05 04 fd 48 01           comiss    xmm0, dword ptr [0x148fd04]
006FC151  72 77                          jb        0x6fc1ca
006FC153  8b 96 9c 01 00 00              mov       edx, dword ptr [esi + 0x19c]
006FC159  8b 42 10                       mov       eax, dword ptr [edx + 0x10]
006FC15C  8d 8e 9c 01 00 00              lea       ecx, [esi + 0x19c]
006FC162  6a 01                          push      1
006FC164  51                             push      ecx
006FC165  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006FC16A  ff d0                          call      eax
006FC16C  f3 0f 10 96 c8 01 00 00        movss     xmm2, dword ptr [esi + 0x1c8]
006FC174  f3 0f 10 0d 80 b2 1b 01        movss     xmm1, dword ptr [0x11bb280]
006FC17C  0f 2e d1                       ucomiss   xmm2, xmm1
006FC17F  9f                             lahf
006FC180  f6 c4 44                       test      ah, 0x44
006FC183  7b 35                          jnp       0x6fc1ba
006FC185  f3 0f 10 86 c0 01 00 00        movss     xmm0, dword ptr [esi + 0x1c0]
006FC18D  f3 0f 5c c2                    subss     xmm0, xmm2
006FC191  0f 2f 05 04 fd 48 01           comiss    xmm0, dword ptr [0x148fd04]
006FC198  76 18                          jbe       0x6fc1b2
006FC19A  f2 0f 10 15 a8 10 64 01        movsd     xmm2, qword ptr [0x16410a8]
006FC1A2  66 0f 5a d2                    cvtpd2ps  xmm2, xmm2
006FC1A6  f3 0f 58 d0                    addss     xmm2, xmm0
006FC1AA  f3 0f 11 96 c0 01 00 00        movss     dword ptr [esi + 0x1c0], xmm2
006FC1B2  f3 0f 11 8e c8 01 00 00        movss     dword ptr [esi + 0x1c8], xmm1
006FC1BA  f3 0f 11 8e d8 01 00 00        movss     dword ptr [esi + 0x1d8], xmm1
006FC1C2  f2 0f 10 15 a8 10 64 01        movsd     xmm2, qword ptr [0x16410a8]
006FC1CA  8b 86 e4 01 00 00              mov       eax, dword ptr [esi + 0x1e4]
006FC1D0  83 e8 00                       sub       eax, 0
006FC1D3  55                             push      ebp
006FC1D4  0f 84 4d 01 00 00              je        0x6fc327
006FC1DA  48                             dec       eax
006FC1DB  0f 85 07 02 00 00              jne       0x6fc3e8
006FC1E1  f3 0f 10 86 a8 01 00 00        movss     xmm0, dword ptr [esi + 0x1a8]
006FC1E9  8d ae 9c 01 00 00              lea       ebp, [esi + 0x19c]
006FC1EF  0f 2e c1                       ucomiss   xmm0, xmm1
006FC1F2  9f                             lahf
006FC1F3  f6 c4 44                       test      ah, 0x44
006FC1F6  7a 12                          jp        0x6fc20a
006FC1F8  66 0f 5a c2                    cvtpd2ps  xmm0, xmm2
006FC1FC  0f 2f 45 04                    comiss    xmm0, dword ptr [ebp + 4]
006FC200  73 12                          jae       0x6fc214
006FC202  5d                             pop       ebp
006FC203  5f                             pop       edi
006FC204  5e                             pop       esi
006FC205  5b                             pop       ebx
006FC206  83 c4 1c                       add       esp, 0x1c
006FC209  c3                             ret
006FC20A  0f 2f 45 04                    comiss    xmm0, dword ptr [ebp + 4]
006FC20E  0f 82 d4 01 00 00              jb        0x6fc3e8
006FC214  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006FC21A  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FC220  8b 9a 84 00 00 00              mov       ebx, dword ptr [edx + 0x84]
006FC226  8d 44 24 1c                    lea       eax, [esp + 0x1c]
006FC22A  50                             push      eax
006FC22B  e8 b0 9f 07 00                 call      0x7761e0
006FC230  8b 08                          mov       ecx, dword ptr [eax]
006FC232  51                             push      ecx
006FC233  8b cb                          mov       ecx, ebx
006FC235  8d be bc 01 00 00              lea       edi, [esi + 0x1bc]
006FC23B  e8 c0 6a fe ff                 call      0x6e2d00
006FC240  d9 5c 24 14                    fstp      dword ptr [esp + 0x14]
006FC244  8b cd                          mov       ecx, ebp
006FC246  e8 e5 86 fc ff                 call      0x6c4930
006FC24B  d8 44 24 14                    fadd      dword ptr [esp + 0x14]
006FC24F  8b cf                          mov       ecx, edi
006FC251  d9 5c 24 14                    fstp      dword ptr [esp + 0x14]
006FC255  e8 d6 86 fc ff                 call      0x6c4930
006FC25A  d9 44 24 14                    fld       dword ptr [esp + 0x14]
006FC25E  df f1                          fcompi    st(1)
006FC260  dd d8                          fstp      st(0)
006FC262  76 64                          jbe       0x6fc2c8
006FC264  8b b6 d0 01 00 00              mov       esi, dword ptr [esi + 0x1d0]
006FC26A  dd 05 a8 10 64 01              fld       qword ptr [0x16410a8]
006FC270  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006FC276  d9 5c 24 10                    fstp      dword ptr [esp + 0x10]
006FC27A  8b 07                          mov       eax, dword ptr [edi]
006FC27C  8b 9a 84 00 00 00              mov       ebx, dword ptr [edx + 0x84]
006FC282  8d 4c 24 20                    lea       ecx, [esp + 0x20]
006FC286  51                             push      ecx
006FC287  8b ce                          mov       ecx, esi
006FC289  89 44 24 1c                    mov       dword ptr [esp + 0x1c], eax
006FC28D  e8 4e 9f 07 00                 call      0x7761e0
006FC292  8b 10                          mov       edx, dword ptr [eax]
006FC294  6a 00                          push      0
006FC296  52                             push      edx
006FC297  8b cb                          mov       ecx, ebx
006FC299  e8 62 6a fe ff                 call      0x6e2d00
006FC29E  d9 5c 24 18                    fstp      dword ptr [esp + 0x18]
006FC2A2  8b cd                          mov       ecx, ebp
006FC2A4  e8 87 86 fc ff                 call      0x6c4930
006FC2A9  d8 44 24 18                    fadd      dword ptr [esp + 0x18]
006FC2AD  8b 44 24 1c                    mov       eax, dword ptr [esp + 0x1c]
006FC2B1  8b 50 0c                       mov       edx, dword ptr [eax + 0xc]
006FC2B4  d8 64 24 14                    fsub      dword ptr [esp + 0x14]
006FC2B8  51                             push      ecx
006FC2B9  8b cf                          mov       ecx, edi
006FC2BB  d9 1c 24                       fstp      dword ptr [esp]
006FC2BE  ff d2                          call      edx
006FC2C0  5d                             pop       ebp
006FC2C1  5f                             pop       edi
006FC2C2  5e                             pop       esi
006FC2C3  5b                             pop       ebx
006FC2C4  83 c4 1c                       add       esp, 0x1c
006FC2C7  c3                             ret
006FC2C8  e8 d3 84 fc ff                 call      0x6c47a0
006FC2CD  84 c0                          test      al, al
006FC2CF  0f 84 13 01 00 00              je        0x6fc3e8
006FC2D5  8b 07                          mov       eax, dword ptr [edi]
006FC2D7  8b 50 1c                       mov       edx, dword ptr [eax + 0x1c]
006FC2DA  fe 86 f5 01 00 00              inc       byte ptr [esi + 0x1f5]
006FC2E0  ff d2                          call      edx
006FC2E2  83 be e4 01 00 00 00           cmp       dword ptr [esi + 0x1e4], 0
006FC2E9  74 0a                          je        0x6fc2f5
006FC2EB  c7 86 e4 01 00 00 00 00 00 00  mov       dword ptr [esi + 0x1e4], 0
006FC2F5  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006FC2FA  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FC300  8b b8 84 00 00 00              mov       edi, dword ptr [eax + 0x84]
006FC306  8b 5d 00                       mov       ebx, dword ptr [ebp]
006FC309  8d 54 24 24                    lea       edx, [esp + 0x24]
006FC30D  52                             push      edx
006FC30E  e8 cd 9e 07 00                 call      0x7761e0
006FC313  8b 00                          mov       eax, dword ptr [eax]
006FC315  6a 00                          push      0
006FC317  50                             push      eax
006FC318  8b cf                          mov       ecx, edi
006FC31A  e8 41 69 fe ff                 call      0x6e2c60
006FC31F  51                             push      ecx
006FC320  8b cd                          mov       ecx, ebp
006FC322  e9 a9 00 00 00                 jmp       0x6fc3d0
006FC327  f3 0f 10 86 a8 01 00 00        movss     xmm0, dword ptr [esi + 0x1a8]
006FC32F  0f 2e c1                       ucomiss   xmm0, xmm1
006FC332  9f                             lahf
006FC333  f6 c4 44                       test      ah, 0x44
006FC336  7a 15                          jp        0x6fc34d
006FC338  66 0f 5a c2                    cvtpd2ps  xmm0, xmm2
006FC33C  0f 2f 86 a0 01 00 00           comiss    xmm0, dword ptr [esi + 0x1a0]
006FC343  73 15                          jae       0x6fc35a
006FC345  5d                             pop       ebp
006FC346  5f                             pop       edi
006FC347  5e                             pop       esi
006FC348  5b                             pop       ebx
006FC349  83 c4 1c                       add       esp, 0x1c
006FC34C  c3                             ret
006FC34D  0f 2f 86 a0 01 00 00           comiss    xmm0, dword ptr [esi + 0x1a0]
006FC354  0f 82 8e 00 00 00              jb        0x6fc3e8
006FC35A  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FC360  c7 86 e4 01 00 00 01 00 00 00  mov       dword ptr [esi + 0x1e4], 1
006FC36A  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006FC36F  8b 98 84 00 00 00              mov       ebx, dword ptr [eax + 0x84]
006FC375  8d 54 24 18                    lea       edx, [esp + 0x18]
006FC379  52                             push      edx
006FC37A  e8 61 9e 07 00                 call      0x7761e0
006FC37F  8b 00                          mov       eax, dword ptr [eax]
006FC381  50                             push      eax
006FC382  8b cb                          mov       ecx, ebx
006FC384  e8 c7 69 fe ff                 call      0x6e2d50
006FC389  0f b6 8e f5 01 00 00           movzx     ecx, byte ptr [esi + 0x1f5]
006FC390  3b c8                          cmp       ecx, eax
006FC392  72 07                          jb        0x6fc39b
006FC394  c6 86 f4 01 00 00 01           mov       byte ptr [esi + 0x1f4], 1
006FC39B  8b 15 88 0c 6f 01              mov       edx, dword ptr [0x16f0c88]
006FC3A1  8b 8e d0 01 00 00              mov       ecx, dword ptr [esi + 0x1d0]
006FC3A7  8b aa 84 00 00 00              mov       ebp, dword ptr [edx + 0x84]
006FC3AD  8b 9e 9c 01 00 00              mov       ebx, dword ptr [esi + 0x19c]
006FC3B3  8d 44 24 28                    lea       eax, [esp + 0x28]
006FC3B7  50                             push      eax
006FC3B8  e8 23 9e 07 00                 call      0x7761e0
006FC3BD  8b 08                          mov       ecx, dword ptr [eax]
006FC3BF  6a 00                          push      0
006FC3C1  51                             push      ecx
006FC3C2  8b cd                          mov       ecx, ebp
006FC3C4  e8 e7 68 fe ff                 call      0x6e2cb0
006FC3C9  51                             push      ecx
006FC3CA  8d 8e 9c 01 00 00              lea       ecx, [esi + 0x19c]
006FC3D0  8b 53 0c                       mov       edx, dword ptr [ebx + 0xc]
006FC3D3  d9 1c 24                       fstp      dword ptr [esp]
006FC3D6  ff d2                          call      edx
006FC3D8  6a 01                          push      1
006FC3DA  8b ce                          mov       ecx, esi
006FC3DC  c6 86 f2 01 00 00 01           mov       byte ptr [esi + 0x1f2], 1
006FC3E3  e8 d8 25 fd ff                 call      0x6ce9c0
006FC3E8  5d                             pop       ebp
006FC3E9  5f                             pop       edi
006FC3EA  5e                             pop       esi
006FC3EB  5b                             pop       ebx
006FC3EC  83 c4 1c                       add       esp, 0x1c
006FC3EF  c3                             ret

;==============================================================================
; MENACE_RESET_OR_START 0x006FC3F0..0x006FC450
006FC3F0  53                             push      ebx
006FC3F1  56                             push      esi
006FC3F2  8b f1                          mov       esi, ecx
006FC3F4  6a 03                          push      3
006FC3F6  6a 02                          push      2
006FC3F8  b9 24 13 64 01                 mov       ecx, 0x1641324
006FC3FD  32 db                          xor       bl, bl
006FC3FF  66 c7 86 f5 01 00 00 00 00     mov       word ptr [esi + 0x1f5], 0
006FC408  e8 33 6c 08 00                 call      0x783040
006FC40D  6a 01                          push      1
006FC40F  51                             push      ecx
006FC410  88 86 f7 01 00 00              mov       byte ptr [esi + 0x1f7], al
006FC416  66 c7 86 f3 01 00 00 00 00     mov       word ptr [esi + 0x1f3], 0
006FC41F  8b ce                          mov       ecx, esi
006FC421  38 5c 24 14                    cmp       byte ptr [esp + 0x14], bl
006FC425  74 17                          je        0x6fc43e
006FC427  f3 0f 10 05 34 ed 1b 01        movss     xmm0, dword ptr [0x11bed34]
006FC42F  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006FC434  e8 97 7e ff ff                 call      0x6f42d0
006FC439  5e                             pop       esi
006FC43A  5b                             pop       ebx
006FC43B  c2 04 00                       ret       4
006FC43E  0f 57 c0                       xorps     xmm0, xmm0
006FC441  f3 0f 11 04 24                 movss     dword ptr [esp], xmm0
006FC446  e8 85 7e ff ff                 call      0x6f42d0
006FC44B  5e                             pop       esi
006FC44C  5b                             pop       ebx
006FC44D  c2 04 00                       ret       4

;==============================================================================
; CONFIG_GET_MIN_DISTANCE 0x006E2C60..0x006E2CA6
006E2C60  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006E2C65  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006E2C6B  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006E2C6E  8b 40 08                       mov       eax, dword ptr [eax + 8]
006E2C71  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006E2C74  8b 41 08                       mov       eax, dword ptr [ecx + 8]
006E2C77  8b 4c 24 04                    mov       ecx, dword ptr [esp + 4]
006E2C7B  8b 04 88                       mov       eax, dword ptr [eax + ecx*4]
006E2C7E  f3 0f 10 02                    movss     xmm0, dword ptr [edx]
006E2C82  f3 0f 58 00                    addss     xmm0, dword ptr [eax]
006E2C86  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006E2C8E  0f 2f c8                       comiss    xmm1, xmm0
006E2C91  f3 0f 11 44 24 04              movss     dword ptr [esp + 4], xmm0
006E2C97  76 06                          jbe       0x6e2c9f
006E2C99  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006E2C9F  d9 44 24 04                    fld       dword ptr [esp + 4]
006E2CA3  c2 04 00                       ret       4

;==============================================================================
; CONFIG_GET_MAX_DISTANCE 0x006E2CB0..0x006E2CF8
006E2CB0  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006E2CB5  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006E2CBB  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006E2CBE  8b 40 08                       mov       eax, dword ptr [eax + 8]
006E2CC1  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006E2CC4  8b 41 08                       mov       eax, dword ptr [ecx + 8]
006E2CC7  8b 4c 24 04                    mov       ecx, dword ptr [esp + 4]
006E2CCB  8b 04 88                       mov       eax, dword ptr [eax + ecx*4]
006E2CCE  f3 0f 10 42 04                 movss     xmm0, dword ptr [edx + 4]
006E2CD3  f3 0f 58 40 04                 addss     xmm0, dword ptr [eax + 4]
006E2CD8  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006E2CE0  0f 2f c8                       comiss    xmm1, xmm0
006E2CE3  f3 0f 11 44 24 04              movss     dword ptr [esp + 4], xmm0
006E2CE9  76 06                          jbe       0x6e2cf1
006E2CEB  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006E2CF1  d9 44 24 04                    fld       dword ptr [esp + 4]
006E2CF5  c2 04 00                       ret       4

;==============================================================================
; CONFIG_GET_SWEEP_HALF_WIDTH 0x006E2D00..0x006E2D48
006E2D00  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006E2D05  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006E2D0B  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006E2D0E  8b 40 08                       mov       eax, dword ptr [eax + 8]
006E2D11  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006E2D14  8b 41 08                       mov       eax, dword ptr [ecx + 8]
006E2D17  8b 4c 24 04                    mov       ecx, dword ptr [esp + 4]
006E2D1B  8b 04 88                       mov       eax, dword ptr [eax + ecx*4]
006E2D1E  f3 0f 10 42 30                 movss     xmm0, dword ptr [edx + 0x30]
006E2D23  f3 0f 58 40 30                 addss     xmm0, dword ptr [eax + 0x30]
006E2D28  f3 0f 10 0d 18 1c 2f 01        movss     xmm1, dword ptr [0x12f1c18]
006E2D30  0f 2f c8                       comiss    xmm1, xmm0
006E2D33  f3 0f 11 44 24 04              movss     dword ptr [esp + 4], xmm0
006E2D39  76 06                          jbe       0x6e2d41
006E2D3B  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006E2D41  d9 44 24 04                    fld       dword ptr [esp + 4]
006E2D45  c2 04 00                       ret       4

;==============================================================================
; CONFIG_GET_MAX_MENACES 0x006E2D50..0x006E2DBC
006E2D50  83 ec 08                       sub       esp, 8
006E2D53  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006E2D58  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006E2D5E  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006E2D61  8b 40 08                       mov       eax, dword ptr [eax + 8]
006E2D64  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006E2D67  8b 41 08                       mov       eax, dword ptr [ecx + 8]
006E2D6A  8b 4c 24 0c                    mov       ecx, dword ptr [esp + 0xc]
006E2D6E  8b 04 88                       mov       eax, dword ptr [eax + ecx*4]
006E2D71  f3 0f 10 42 34                 movss     xmm0, dword ptr [edx + 0x34]
006E2D76  f3 0f 58 40 34                 addss     xmm0, dword ptr [eax + 0x34]
006E2D7B  f3 0f 10 0d 34 ed 1b 01        movss     xmm1, dword ptr [0x11bed34]
006E2D83  0f 2f c8                       comiss    xmm1, xmm0
006E2D86  f3 0f 11 44 24 0c              movss     dword ptr [esp + 0xc], xmm0
006E2D8C  76 06                          jbe       0x6e2d94
006E2D8E  f3 0f 11 4c 24 0c              movss     dword ptr [esp + 0xc], xmm1
006E2D94  d9 44 24 0c                    fld       dword ptr [esp + 0xc]
006E2D98  d9 7c 24 0c                    fnstcw    word ptr [esp + 0xc]
006E2D9C  0f b7 44 24 0c                 movzx     eax, word ptr [esp + 0xc]
006E2DA1  0d 00 0c 00 00                 or        eax, 0xc00
006E2DA6  89 04 24                       mov       dword ptr [esp], eax
006E2DA9  d9 2c 24                       fldcw     word ptr [esp]
006E2DAC  df 3c 24                       fistp     qword ptr [esp]
006E2DAF  8b 04 24                       mov       eax, dword ptr [esp]
006E2DB2  d9 6c 24 0c                    fldcw     word ptr [esp + 0xc]
006E2DB6  83 c4 08                       add       esp, 8
006E2DB9  c2 04 00                       ret       4

;==============================================================================
; CONFIG_GET_GAUGE_FILL_SECONDS 0x006E2DC0..0x006E2E08
006E2DC0  a1 88 0c 6f 01                 mov       eax, dword ptr [0x16f0c88]
006E2DC5  8b 80 88 00 00 00              mov       eax, dword ptr [eax + 0x88]
006E2DCB  8b 50 24                       mov       edx, dword ptr [eax + 0x24]
006E2DCE  8b 40 08                       mov       eax, dword ptr [eax + 8]
006E2DD1  8b 14 90                       mov       edx, dword ptr [eax + edx*4]
006E2DD4  8b 41 08                       mov       eax, dword ptr [ecx + 8]
006E2DD7  8b 4c 24 04                    mov       ecx, dword ptr [esp + 4]
006E2DDB  8b 04 88                       mov       eax, dword ptr [eax + ecx*4]
006E2DDE  f3 0f 10 42 38                 movss     xmm0, dword ptr [edx + 0x38]
006E2DE3  f3 0f 58 40 38                 addss     xmm0, dword ptr [eax + 0x38]
006E2DE8  f3 0f 10 0d 7c b2 1b 01        movss     xmm1, dword ptr [0x11bb27c]
006E2DF0  0f 2f c8                       comiss    xmm1, xmm0
006E2DF3  f3 0f 11 44 24 04              movss     dword ptr [esp + 4], xmm0
006E2DF9  76 06                          jbe       0x6e2e01
006E2DFB  f3 0f 11 4c 24 04              movss     dword ptr [esp + 4], xmm1
006E2E01  d9 44 24 04                    fld       dword ptr [esp + 4]
006E2E05  c2 04 00                       ret       4

;==============================================================================
; MICRO_SENSE_CONDITION_EVALUATE 0x006D2D10..0x006D2D4F
006D2D10  8b 41 14                       mov       eax, dword ptr [ecx + 0x14]
006D2D13  56                             push      esi
006D2D14  8b 74 24 08                    mov       esi, dword ptr [esp + 8]
006D2D18  8b 94 86 60 31 00 00           mov       edx, dword ptr [esi + eax*4 + 0x3160]
006D2D1F  85 d2                          test      edx, edx
006D2D21  74 28                          je        0x6d2d4b
006D2D23  8b 84 86 80 31 00 00           mov       eax, dword ptr [esi + eax*4 + 0x3180]
006D2D2A  85 c0                          test      eax, eax
006D2D2C  74 1d                          je        0x6d2d4b
006D2D2E  8b 52 14                       mov       edx, dword ptr [edx + 0x14]
006D2D31  3b 51 18                       cmp       edx, dword ptr [ecx + 0x18]
006D2D34  7c 15                          jl        0x6d2d4b
006D2D36  80 79 1c 00                    cmp       byte ptr [ecx + 0x1c], 0
006D2D3A  74 06                          je        0x6d2d42
006D2D3C  80 78 14 00                    cmp       byte ptr [eax + 0x14], 0
006D2D40  74 09                          je        0x6d2d4b
006D2D42  b8 01 00 00 00                 mov       eax, 1
006D2D47  5e                             pop       esi
006D2D48  c2 08 00                       ret       8
006D2D4B  33 c0                          xor       eax, eax
006D2D4D  5e                             pop       esi

;==============================================================================
; MICRO_MOTIVATION_CONDITION_EVALUATE 0x006D3630..0x006D3820
006D3630  8b 44 24 04                    mov       eax, dword ptr [esp + 4]
006D3634  8b 80 ec 31 00 00              mov       eax, dword ptr [eax + 0x31ec]
006D363A  85 c0                          test      eax, eax
006D363C  0f 84 db 01 00 00              je        0x6d381d
006D3642  8b 49 14                       mov       ecx, dword ptr [ecx + 0x14]
006D3645  49                             dec       ecx
006D3646  83 f9 22                       cmp       ecx, 0x22
006D3649  0f 87 ce 01 00 00              ja        0x6d381d
006D364F  ff 24 8d 24 38 6d 00           jmp       dword ptr [ecx*4 + 0x6d3824]
006D3656  33 c9                          xor       ecx, ecx
006D3658  38 48 1c                       cmp       byte ptr [eax + 0x1c], cl
006D365B  0f 95 c1                       setne     cl
006D365E  8b c1                          mov       eax, ecx
006D3660  c2 08 00                       ret       8
006D3663  33 d2                          xor       edx, edx
006D3665  38 50 1d                       cmp       byte ptr [eax + 0x1d], dl
006D3668  0f 95 c2                       setne     dl
006D366B  8b c2                          mov       eax, edx
006D366D  c2 08 00                       ret       8
006D3670  33 c9                          xor       ecx, ecx
006D3672  38 48 1e                       cmp       byte ptr [eax + 0x1e], cl
006D3675  0f 95 c1                       setne     cl
006D3678  8b c1                          mov       eax, ecx
006D367A  c2 08 00                       ret       8
006D367D  33 d2                          xor       edx, edx
006D367F  38 50 1f                       cmp       byte ptr [eax + 0x1f], dl
006D3682  0f 95 c2                       setne     dl
006D3685  8b c2                          mov       eax, edx
006D3687  c2 08 00                       ret       8
006D368A  33 c9                          xor       ecx, ecx
006D368C  38 48 20                       cmp       byte ptr [eax + 0x20], cl
006D368F  0f 95 c1                       setne     cl
006D3692  8b c1                          mov       eax, ecx
006D3694  c2 08 00                       ret       8
006D3697  33 d2                          xor       edx, edx
006D3699  38 50 21                       cmp       byte ptr [eax + 0x21], dl
006D369C  0f 95 c2                       setne     dl
006D369F  8b c2                          mov       eax, edx
006D36A1  c2 08 00                       ret       8
006D36A4  33 c9                          xor       ecx, ecx
006D36A6  38 48 22                       cmp       byte ptr [eax + 0x22], cl
006D36A9  0f 95 c1                       setne     cl
006D36AC  8b c1                          mov       eax, ecx
006D36AE  c2 08 00                       ret       8
006D36B1  33 d2                          xor       edx, edx
006D36B3  38 50 23                       cmp       byte ptr [eax + 0x23], dl
006D36B6  0f 95 c2                       setne     dl
006D36B9  8b c2                          mov       eax, edx
006D36BB  c2 08 00                       ret       8
006D36BE  33 c9                          xor       ecx, ecx
006D36C0  38 48 24                       cmp       byte ptr [eax + 0x24], cl
006D36C3  0f 95 c1                       setne     cl
006D36C6  8b c1                          mov       eax, ecx
006D36C8  c2 08 00                       ret       8
006D36CB  33 d2                          xor       edx, edx
006D36CD  38 50 25                       cmp       byte ptr [eax + 0x25], dl
006D36D0  0f 95 c2                       setne     dl
006D36D3  8b c2                          mov       eax, edx
006D36D5  c2 08 00                       ret       8
006D36D8  33 c9                          xor       ecx, ecx
006D36DA  38 48 26                       cmp       byte ptr [eax + 0x26], cl
006D36DD  0f 95 c1                       setne     cl
006D36E0  8b c1                          mov       eax, ecx
006D36E2  c2 08 00                       ret       8
006D36E5  33 d2                          xor       edx, edx
006D36E7  38 50 27                       cmp       byte ptr [eax + 0x27], dl
006D36EA  0f 95 c2                       setne     dl
006D36ED  8b c2                          mov       eax, edx
006D36EF  c2 08 00                       ret       8
006D36F2  33 c9                          xor       ecx, ecx
006D36F4  38 48 28                       cmp       byte ptr [eax + 0x28], cl
006D36F7  0f 95 c1                       setne     cl
006D36FA  8b c1                          mov       eax, ecx
006D36FC  c2 08 00                       ret       8
006D36FF  33 d2                          xor       edx, edx
006D3701  38 50 29                       cmp       byte ptr [eax + 0x29], dl
006D3704  0f 95 c2                       setne     dl
006D3707  8b c2                          mov       eax, edx
006D3709  c2 08 00                       ret       8
006D370C  33 c9                          xor       ecx, ecx
006D370E  38 48 2a                       cmp       byte ptr [eax + 0x2a], cl
006D3711  0f 95 c1                       setne     cl
006D3714  8b c1                          mov       eax, ecx
006D3716  c2 08 00                       ret       8
006D3719  33 d2                          xor       edx, edx
006D371B  38 50 2b                       cmp       byte ptr [eax + 0x2b], dl
006D371E  0f 95 c2                       setne     dl
006D3721  8b c2                          mov       eax, edx
006D3723  c2 08 00                       ret       8
006D3726  33 c9                          xor       ecx, ecx
006D3728  38 48 2c                       cmp       byte ptr [eax + 0x2c], cl
006D372B  0f 95 c1                       setne     cl
006D372E  8b c1                          mov       eax, ecx
006D3730  c2 08 00                       ret       8
006D3733  33 d2                          xor       edx, edx
006D3735  38 50 2d                       cmp       byte ptr [eax + 0x2d], dl
006D3738  0f 95 c2                       setne     dl
006D373B  8b c2                          mov       eax, edx
006D373D  c2 08 00                       ret       8
006D3740  33 c9                          xor       ecx, ecx
006D3742  38 48 2e                       cmp       byte ptr [eax + 0x2e], cl
006D3745  0f 95 c1                       setne     cl
006D3748  8b c1                          mov       eax, ecx
006D374A  c2 08 00                       ret       8
006D374D  33 d2                          xor       edx, edx
006D374F  38 50 2f                       cmp       byte ptr [eax + 0x2f], dl
006D3752  0f 95 c2                       setne     dl
006D3755  8b c2                          mov       eax, edx
006D3757  c2 08 00                       ret       8
006D375A  33 c9                          xor       ecx, ecx
006D375C  38 48 30                       cmp       byte ptr [eax + 0x30], cl
006D375F  0f 95 c1                       setne     cl
006D3762  8b c1                          mov       eax, ecx
006D3764  c2 08 00                       ret       8
006D3767  33 d2                          xor       edx, edx
006D3769  38 50 31                       cmp       byte ptr [eax + 0x31], dl
006D376C  0f 95 c2                       setne     dl
006D376F  8b c2                          mov       eax, edx
006D3771  c2 08 00                       ret       8
006D3774  33 c9                          xor       ecx, ecx
006D3776  38 48 32                       cmp       byte ptr [eax + 0x32], cl
006D3779  0f 95 c1                       setne     cl
006D377C  8b c1                          mov       eax, ecx
006D377E  c2 08 00                       ret       8
006D3781  33 d2                          xor       edx, edx
006D3783  38 50 33                       cmp       byte ptr [eax + 0x33], dl
006D3786  0f 95 c2                       setne     dl
006D3789  8b c2                          mov       eax, edx
006D378B  c2 08 00                       ret       8
006D378E  33 c9                          xor       ecx, ecx
006D3790  38 48 34                       cmp       byte ptr [eax + 0x34], cl
006D3793  0f 95 c1                       setne     cl
006D3796  8b c1                          mov       eax, ecx
006D3798  c2 08 00                       ret       8
006D379B  33 d2                          xor       edx, edx
006D379D  38 50 35                       cmp       byte ptr [eax + 0x35], dl
006D37A0  0f 95 c2                       setne     dl
006D37A3  8b c2                          mov       eax, edx
006D37A5  c2 08 00                       ret       8
006D37A8  33 c9                          xor       ecx, ecx
006D37AA  38 48 36                       cmp       byte ptr [eax + 0x36], cl
006D37AD  0f 95 c1                       setne     cl
006D37B0  8b c1                          mov       eax, ecx
006D37B2  c2 08 00                       ret       8
006D37B5  33 d2                          xor       edx, edx
006D37B7  38 50 37                       cmp       byte ptr [eax + 0x37], dl
006D37BA  0f 95 c2                       setne     dl
006D37BD  8b c2                          mov       eax, edx
006D37BF  c2 08 00                       ret       8
006D37C2  33 c9                          xor       ecx, ecx
006D37C4  38 48 38                       cmp       byte ptr [eax + 0x38], cl
006D37C7  0f 95 c1                       setne     cl
006D37CA  8b c1                          mov       eax, ecx
006D37CC  c2 08 00                       ret       8
006D37CF  33 d2                          xor       edx, edx
006D37D1  38 50 39                       cmp       byte ptr [eax + 0x39], dl
006D37D4  0f 95 c2                       setne     dl
006D37D7  8b c2                          mov       eax, edx
006D37D9  c2 08 00                       ret       8
006D37DC  33 c9                          xor       ecx, ecx
006D37DE  38 48 3a                       cmp       byte ptr [eax + 0x3a], cl
006D37E1  0f 95 c1                       setne     cl
006D37E4  8b c1                          mov       eax, ecx
006D37E6  c2 08 00                       ret       8
006D37E9  33 d2                          xor       edx, edx
006D37EB  38 50 3b                       cmp       byte ptr [eax + 0x3b], dl
006D37EE  0f 95 c2                       setne     dl
006D37F1  8b c2                          mov       eax, edx
006D37F3  c2 08 00                       ret       8
006D37F6  33 c9                          xor       ecx, ecx
006D37F8  38 48 3c                       cmp       byte ptr [eax + 0x3c], cl
006D37FB  0f 95 c1                       setne     cl
006D37FE  8b c1                          mov       eax, ecx
006D3800  c2 08 00                       ret       8
006D3803  33 d2                          xor       edx, edx
006D3805  38 50 3d                       cmp       byte ptr [eax + 0x3d], dl
006D3808  0f 95 c2                       setne     dl
006D380B  8b c2                          mov       eax, edx
006D380D  c2 08 00                       ret       8
006D3810  33 c9                          xor       ecx, ecx
006D3812  38 48 3e                       cmp       byte ptr [eax + 0x3e], cl
006D3815  0f 95 c1                       setne     cl
006D3818  8b c1                          mov       eax, ecx
006D381A  c2 08 00                       ret       8
006D381D  33 c0                          xor       eax, eax
