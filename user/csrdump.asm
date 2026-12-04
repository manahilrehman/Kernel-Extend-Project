
user/_csrdump:     file format elf64-littleriscv


Disassembly of section .text:

0000000000000000 <test_invalid_pointers>:
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
       0:	715d                	addi	sp,sp,-80
       2:	e486                	sd	ra,72(sp)
       4:	e0a2                	sd	s0,64(sp)
       6:	0880                	addi	s0,sp,80
  ASSERT(csrdump((struct csr_dump *)0x10000000ULL) == -1,
       8:	10000537          	lui	a0,0x10000
       c:	60f000ef          	jal	e1a <csrdump>
      10:	57fd                	li	a5,-1
      12:	06f51763          	bne	a0,a5,80 <test_invalid_pointers+0x80>
         "unmapped user VA rejected");
  ASSERT(csrdump((struct csr_dump *)(1ULL << 38)) == -1,
      16:	4505                	li	a0,1
      18:	151a                	slli	a0,a0,0x26
      1a:	601000ef          	jal	e1a <csrdump>
      1e:	57fd                	li	a5,-1
      20:	08f51363          	bne	a0,a5,a6 <test_invalid_pointers+0xa6>
         "exact MAXVA rejected");
  ASSERT(csrdump((struct csr_dump *)((1ULL << 38) - 16ULL)) == -1,
      24:	c0000537          	lui	a0,0xc0000
      28:	8169                	srli	a0,a0,0x1a
      2a:	5f1000ef          	jal	e1a <csrdump>
      2e:	57fd                	li	a5,-1
      30:	08f51e63          	bne	a0,a5,cc <test_invalid_pointers+0xcc>
         "MAXVA boundary-straddling pointer rejected");
  ASSERT(csrdump((struct csr_dump *)0xfffffffffffffff0ULL) == -1,
      34:	5541                	li	a0,-16
      36:	5e5000ef          	jal	e1a <csrdump>
      3a:	57fd                	li	a5,-1
      3c:	0af51b63          	bne	a0,a5,f2 <test_invalid_pointers+0xf2>
         "wraparound high pointer rejected");
  ASSERT(csrdump((struct csr_dump *)0x80000000ULL) == -1,
      40:	4505                	li	a0,1
      42:	057e                	slli	a0,a0,0x1f
      44:	5d7000ef          	jal	e1a <csrdump>
      48:	57fd                	li	a5,-1
      4a:	0cf51763          	bne	a0,a5,118 <test_invalid_pointers+0x118>
         "kernel RAM pointer rejected");
  ASSERT(csrdump((struct csr_dump *)test_invalid_pointers) == -1,
      4e:	00000517          	auipc	a0,0x0
      52:	fb250513          	addi	a0,a0,-78 # 0 <test_invalid_pointers>
      56:	5c5000ef          	jal	e1a <csrdump>
      5a:	57fd                	li	a5,-1
      5c:	0ef51163          	bne	a0,a5,13e <test_invalid_pointers+0x13e>
         "read-only user text pointer rejected");

  struct csr_dump valid_d;
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after invalid pointer tests");
      60:	fb040513          	addi	a0,s0,-80
      64:	5b7000ef          	jal	e1a <csrdump>
      68:	0e051e63          	bnez	a0,164 <test_invalid_pointers+0x164>
  printf("[TC-010] PASS: Invalid, unmapped, boundary, kernel, and read-only pointers rejected safely.\n");
      6c:	00001517          	auipc	a0,0x1
      70:	46450513          	addi	a0,a0,1124 # 14d0 <malloc+0x244>
      74:	160010ef          	jal	11d4 <printf>
}
      78:	60a6                	ld	ra,72(sp)
      7a:	6406                	ld	s0,64(sp)
      7c:	6161                	addi	sp,sp,80
      7e:	8082                	ret
  ASSERT(csrdump((struct csr_dump *)0x10000000ULL) == -1,
      80:	0a300693          	li	a3,163
      84:	00001617          	auipc	a2,0x1
      88:	2fc60613          	addi	a2,a2,764 # 1380 <malloc+0xf4>
      8c:	00001597          	auipc	a1,0x1
      90:	30458593          	addi	a1,a1,772 # 1390 <malloc+0x104>
      94:	00001517          	auipc	a0,0x1
      98:	31c50513          	addi	a0,a0,796 # 13b0 <malloc+0x124>
      9c:	138010ef          	jal	11d4 <printf>
      a0:	4505                	li	a0,1
      a2:	461000ef          	jal	d02 <exit>
  ASSERT(csrdump((struct csr_dump *)(1ULL << 38)) == -1,
      a6:	0a500693          	li	a3,165
      aa:	00001617          	auipc	a2,0x1
      ae:	2d660613          	addi	a2,a2,726 # 1380 <malloc+0xf4>
      b2:	00001597          	auipc	a1,0x1
      b6:	32658593          	addi	a1,a1,806 # 13d8 <malloc+0x14c>
      ba:	00001517          	auipc	a0,0x1
      be:	2f650513          	addi	a0,a0,758 # 13b0 <malloc+0x124>
      c2:	112010ef          	jal	11d4 <printf>
      c6:	4505                	li	a0,1
      c8:	43b000ef          	jal	d02 <exit>
  ASSERT(csrdump((struct csr_dump *)((1ULL << 38) - 16ULL)) == -1,
      cc:	0a700693          	li	a3,167
      d0:	00001617          	auipc	a2,0x1
      d4:	2b060613          	addi	a2,a2,688 # 1380 <malloc+0xf4>
      d8:	00001597          	auipc	a1,0x1
      dc:	31858593          	addi	a1,a1,792 # 13f0 <malloc+0x164>
      e0:	00001517          	auipc	a0,0x1
      e4:	2d050513          	addi	a0,a0,720 # 13b0 <malloc+0x124>
      e8:	0ec010ef          	jal	11d4 <printf>
      ec:	4505                	li	a0,1
      ee:	415000ef          	jal	d02 <exit>
  ASSERT(csrdump((struct csr_dump *)0xfffffffffffffff0ULL) == -1,
      f2:	0a900693          	li	a3,169
      f6:	00001617          	auipc	a2,0x1
      fa:	28a60613          	addi	a2,a2,650 # 1380 <malloc+0xf4>
      fe:	00001597          	auipc	a1,0x1
     102:	32258593          	addi	a1,a1,802 # 1420 <malloc+0x194>
     106:	00001517          	auipc	a0,0x1
     10a:	2aa50513          	addi	a0,a0,682 # 13b0 <malloc+0x124>
     10e:	0c6010ef          	jal	11d4 <printf>
     112:	4505                	li	a0,1
     114:	3ef000ef          	jal	d02 <exit>
  ASSERT(csrdump((struct csr_dump *)0x80000000ULL) == -1,
     118:	0ab00693          	li	a3,171
     11c:	00001617          	auipc	a2,0x1
     120:	26460613          	addi	a2,a2,612 # 1380 <malloc+0xf4>
     124:	00001597          	auipc	a1,0x1
     128:	32458593          	addi	a1,a1,804 # 1448 <malloc+0x1bc>
     12c:	00001517          	auipc	a0,0x1
     130:	28450513          	addi	a0,a0,644 # 13b0 <malloc+0x124>
     134:	0a0010ef          	jal	11d4 <printf>
     138:	4505                	li	a0,1
     13a:	3c9000ef          	jal	d02 <exit>
  ASSERT(csrdump((struct csr_dump *)test_invalid_pointers) == -1,
     13e:	0ad00693          	li	a3,173
     142:	00001617          	auipc	a2,0x1
     146:	23e60613          	addi	a2,a2,574 # 1380 <malloc+0xf4>
     14a:	00001597          	auipc	a1,0x1
     14e:	31e58593          	addi	a1,a1,798 # 1468 <malloc+0x1dc>
     152:	00001517          	auipc	a0,0x1
     156:	25e50513          	addi	a0,a0,606 # 13b0 <malloc+0x124>
     15a:	07a010ef          	jal	11d4 <printf>
     15e:	4505                	li	a0,1
     160:	3a3000ef          	jal	d02 <exit>
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after invalid pointer tests");
     164:	0b100693          	li	a3,177
     168:	00001617          	auipc	a2,0x1
     16c:	21860613          	addi	a2,a2,536 # 1380 <malloc+0xf4>
     170:	00001597          	auipc	a1,0x1
     174:	32058593          	addi	a1,a1,800 # 1490 <malloc+0x204>
     178:	00001517          	auipc	a0,0x1
     17c:	23850513          	addi	a0,a0,568 # 13b0 <malloc+0x124>
     180:	054010ef          	jal	11d4 <printf>
     184:	4505                	li	a0,1
     186:	37d000ef          	jal	d02 <exit>

000000000000018a <test_syscall_wiring>:
{
     18a:	711d                	addi	sp,sp,-96
     18c:	ec86                	sd	ra,88(sp)
     18e:	e8a2                	sd	s0,80(sp)
     190:	e4a6                	sd	s1,72(sp)
     192:	1080                	addi	s0,sp,96
  memset(&d, 0, sizeof(d));
     194:	fa040493          	addi	s1,s0,-96
     198:	04000613          	li	a2,64
     19c:	4581                	li	a1,0
     19e:	8526                	mv	a0,s1
     1a0:	139000ef          	jal	ad8 <memset>
  int rc = csrdump(&d);
     1a4:	8526                	mv	a0,s1
     1a6:	475000ef          	jal	e1a <csrdump>
  ASSERT(rc == 0, "SYS_csrdump (36) returned 0");
     1aa:	ed01                	bnez	a0,1c2 <test_syscall_wiring+0x38>
  printf("[TC-011] PASS: Syscall dispatch number 36 (SYS_csrdump) and user stubs confirmed working.\n");
     1ac:	00001517          	auipc	a0,0x1
     1b0:	3a450513          	addi	a0,a0,932 # 1550 <malloc+0x2c4>
     1b4:	020010ef          	jal	11d4 <printf>
}
     1b8:	60e6                	ld	ra,88(sp)
     1ba:	6446                	ld	s0,80(sp)
     1bc:	64a6                	ld	s1,72(sp)
     1be:	6125                	addi	sp,sp,96
     1c0:	8082                	ret
  ASSERT(rc == 0, "SYS_csrdump (36) returned 0");
     1c2:	46fd                	li	a3,31
     1c4:	00001617          	auipc	a2,0x1
     1c8:	1bc60613          	addi	a2,a2,444 # 1380 <malloc+0xf4>
     1cc:	00001597          	auipc	a1,0x1
     1d0:	36458593          	addi	a1,a1,868 # 1530 <malloc+0x2a4>
     1d4:	00001517          	auipc	a0,0x1
     1d8:	1dc50513          	addi	a0,a0,476 # 13b0 <malloc+0x124>
     1dc:	7f9000ef          	jal	11d4 <printf>
     1e0:	4505                	li	a0,1
     1e2:	321000ef          	jal	d02 <exit>

00000000000001e6 <test_basic_csrdump>:
{
     1e6:	711d                	addi	sp,sp,-96
     1e8:	ec86                	sd	ra,88(sp)
     1ea:	e8a2                	sd	s0,80(sp)
     1ec:	e4a6                	sd	s1,72(sp)
     1ee:	1080                	addi	s0,sp,96
  memset(&d, 0xaa, sizeof(d));
     1f0:	fa040493          	addi	s1,s0,-96
     1f4:	04000613          	li	a2,64
     1f8:	0aa00593          	li	a1,170
     1fc:	8526                	mv	a0,s1
     1fe:	0db000ef          	jal	ad8 <memset>
  int rc = csrdump(&d);
     202:	8526                	mv	a0,s1
     204:	417000ef          	jal	e1a <csrdump>
  ASSERT(rc == 0, "csrdump(&d) succeeds");
     208:	e93d                	bnez	a0,27e <test_basic_csrdump+0x98>
  ASSERT(d.satp != 0 && d.sstatus != 0 && d.stvec != 0,
     20a:	fa843783          	ld	a5,-88(s0)
     20e:	cbd9                	beqz	a5,2a4 <test_basic_csrdump+0xbe>
     210:	fa043783          	ld	a5,-96(s0)
     214:	cbc1                	beqz	a5,2a4 <test_basic_csrdump+0xbe>
     216:	fd843783          	ld	a5,-40(s0)
     21a:	c7c9                	beqz	a5,2a4 <test_basic_csrdump+0xbe>
  printf("  [CSRDUMP] %s\n", label);
     21c:	00001597          	auipc	a1,0x1
     220:	3d458593          	addi	a1,a1,980 # 15f0 <malloc+0x364>
     224:	00001517          	auipc	a0,0x1
     228:	3ec50513          	addi	a0,a0,1004 # 1610 <malloc+0x384>
     22c:	7a9000ef          	jal	11d4 <printf>
  printf("    sstatus=0x%lx satp=0x%lx scause=0x%lx stval=0x%lx\n",
     230:	fb843703          	ld	a4,-72(s0)
     234:	fb043683          	ld	a3,-80(s0)
     238:	fa843603          	ld	a2,-88(s0)
     23c:	fa043583          	ld	a1,-96(s0)
     240:	00001517          	auipc	a0,0x1
     244:	3e050513          	addi	a0,a0,992 # 1620 <malloc+0x394>
     248:	78d000ef          	jal	11d4 <printf>
  printf("    sie=0x%lx sip=0x%lx sepc=0x%lx stvec=0x%lx\n",
     24c:	fd843703          	ld	a4,-40(s0)
     250:	fd043683          	ld	a3,-48(s0)
     254:	fc843603          	ld	a2,-56(s0)
     258:	fc043583          	ld	a1,-64(s0)
     25c:	00001517          	auipc	a0,0x1
     260:	3fc50513          	addi	a0,a0,1020 # 1658 <malloc+0x3cc>
     264:	771000ef          	jal	11d4 <printf>
  printf("[TC-001] PASS: Basic csrdump(&d) succeeded and populated struct csr_dump.\n");
     268:	00001517          	auipc	a0,0x1
     26c:	42050513          	addi	a0,a0,1056 # 1688 <malloc+0x3fc>
     270:	765000ef          	jal	11d4 <printf>
}
     274:	60e6                	ld	ra,88(sp)
     276:	6446                	ld	s0,80(sp)
     278:	64a6                	ld	s1,72(sp)
     27a:	6125                	addi	sp,sp,96
     27c:	8082                	ret
  ASSERT(rc == 0, "csrdump(&d) succeeds");
     27e:	02900693          	li	a3,41
     282:	00001617          	auipc	a2,0x1
     286:	0fe60613          	addi	a2,a2,254 # 1380 <malloc+0xf4>
     28a:	00001597          	auipc	a1,0x1
     28e:	32658593          	addi	a1,a1,806 # 15b0 <malloc+0x324>
     292:	00001517          	auipc	a0,0x1
     296:	11e50513          	addi	a0,a0,286 # 13b0 <malloc+0x124>
     29a:	73b000ef          	jal	11d4 <printf>
     29e:	4505                	li	a0,1
     2a0:	263000ef          	jal	d02 <exit>
  ASSERT(d.satp != 0 && d.sstatus != 0 && d.stvec != 0,
     2a4:	02a00693          	li	a3,42
     2a8:	00001617          	auipc	a2,0x1
     2ac:	0d860613          	addi	a2,a2,216 # 1380 <malloc+0xf4>
     2b0:	00001597          	auipc	a1,0x1
     2b4:	31858593          	addi	a1,a1,792 # 15c8 <malloc+0x33c>
     2b8:	00001517          	auipc	a0,0x1
     2bc:	0f850513          	addi	a0,a0,248 # 13b0 <malloc+0x124>
     2c0:	715000ef          	jal	11d4 <printf>
     2c4:	4505                	li	a0,1
     2c6:	23d000ef          	jal	d02 <exit>

00000000000002ca <test_satp_sv39>:
{
     2ca:	715d                	addi	sp,sp,-80
     2cc:	e486                	sd	ra,72(sp)
     2ce:	e0a2                	sd	s0,64(sp)
     2d0:	0880                	addi	s0,sp,80
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     2d2:	fb040513          	addi	a0,s0,-80
     2d6:	345000ef          	jal	e1a <csrdump>
     2da:	e50d                	bnez	a0,304 <test_satp_sv39+0x3a>
  uint64 mode = d.satp >> 60;
     2dc:	fb843783          	ld	a5,-72(s0)
  ASSERT(d.satp != 0, "satp is non-zero");
     2e0:	c7a9                	beqz	a5,32a <test_satp_sv39+0x60>
  uint64 mode = d.satp >> 60;
     2e2:	03c7d713          	srli	a4,a5,0x3c
  ASSERT(mode == 8ULL, "satp mode == 8 (Sv39)");
     2e6:	46a1                	li	a3,8
     2e8:	06d71463          	bne	a4,a3,350 <test_satp_sv39+0x86>
  uint64 ppn = d.satp & 0xFFFFFFFFFFFULL;
     2ec:	07d2                	slli	a5,a5,0x14
  ASSERT(ppn != 0ULL, "satp PPN is non-zero");
     2ee:	c7c1                	beqz	a5,376 <test_satp_sv39+0xac>
  printf("[TC-002] PASS: satp reflects active Sv39 paging (mode=8, PPN != 0).\n");
     2f0:	00001517          	auipc	a0,0x1
     2f4:	43050513          	addi	a0,a0,1072 # 1720 <malloc+0x494>
     2f8:	6dd000ef          	jal	11d4 <printf>
}
     2fc:	60a6                	ld	ra,72(sp)
     2fe:	6406                	ld	s0,64(sp)
     300:	6161                	addi	sp,sp,80
     302:	8082                	ret
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     304:	03400693          	li	a3,52
     308:	00001617          	auipc	a2,0x1
     30c:	07860613          	addi	a2,a2,120 # 1380 <malloc+0xf4>
     310:	00001597          	auipc	a1,0x1
     314:	2a058593          	addi	a1,a1,672 # 15b0 <malloc+0x324>
     318:	00001517          	auipc	a0,0x1
     31c:	09850513          	addi	a0,a0,152 # 13b0 <malloc+0x124>
     320:	6b5000ef          	jal	11d4 <printf>
     324:	4505                	li	a0,1
     326:	1dd000ef          	jal	d02 <exit>
  ASSERT(d.satp != 0, "satp is non-zero");
     32a:	03700693          	li	a3,55
     32e:	00001617          	auipc	a2,0x1
     332:	05260613          	addi	a2,a2,82 # 1380 <malloc+0xf4>
     336:	00001597          	auipc	a1,0x1
     33a:	3a258593          	addi	a1,a1,930 # 16d8 <malloc+0x44c>
     33e:	00001517          	auipc	a0,0x1
     342:	07250513          	addi	a0,a0,114 # 13b0 <malloc+0x124>
     346:	68f000ef          	jal	11d4 <printf>
     34a:	4505                	li	a0,1
     34c:	1b7000ef          	jal	d02 <exit>
  ASSERT(mode == 8ULL, "satp mode == 8 (Sv39)");
     350:	03800693          	li	a3,56
     354:	00001617          	auipc	a2,0x1
     358:	02c60613          	addi	a2,a2,44 # 1380 <malloc+0xf4>
     35c:	00001597          	auipc	a1,0x1
     360:	39458593          	addi	a1,a1,916 # 16f0 <malloc+0x464>
     364:	00001517          	auipc	a0,0x1
     368:	04c50513          	addi	a0,a0,76 # 13b0 <malloc+0x124>
     36c:	669000ef          	jal	11d4 <printf>
     370:	4505                	li	a0,1
     372:	191000ef          	jal	d02 <exit>
  ASSERT(ppn != 0ULL, "satp PPN is non-zero");
     376:	03900693          	li	a3,57
     37a:	00001617          	auipc	a2,0x1
     37e:	00660613          	addi	a2,a2,6 # 1380 <malloc+0xf4>
     382:	00001597          	auipc	a1,0x1
     386:	38658593          	addi	a1,a1,902 # 1708 <malloc+0x47c>
     38a:	00001517          	auipc	a0,0x1
     38e:	02650513          	addi	a0,a0,38 # 13b0 <malloc+0x124>
     392:	643000ef          	jal	11d4 <printf>
     396:	4505                	li	a0,1
     398:	16b000ef          	jal	d02 <exit>

000000000000039c <test_sstatus_flags>:
{
     39c:	715d                	addi	sp,sp,-80
     39e:	e486                	sd	ra,72(sp)
     3a0:	e0a2                	sd	s0,64(sp)
     3a2:	0880                	addi	s0,sp,80
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     3a4:	fb040513          	addi	a0,s0,-80
     3a8:	273000ef          	jal	e1a <csrdump>
     3ac:	e515                	bnez	a0,3d8 <test_sstatus_flags+0x3c>
  ASSERT((d.sstatus & (1ULL << 8)) == 0, "SSTATUS_SPP == 0 (entered from U-mode)");
     3ae:	fb043783          	ld	a5,-80(s0)
     3b2:	1007f713          	andi	a4,a5,256
     3b6:	e721                	bnez	a4,3fe <test_sstatus_flags+0x62>
  ASSERT((d.sstatus & (1ULL << 1)) != 0, "SSTATUS_SIE == 1 (interrupts enabled in syscall)");
     3b8:	0027f713          	andi	a4,a5,2
     3bc:	c725                	beqz	a4,424 <test_sstatus_flags+0x88>
  ASSERT((d.sstatus & (1ULL << 5)) != 0, "SSTATUS_SPIE == 1 (previous U-mode interrupts enabled)");
     3be:	0207f793          	andi	a5,a5,32
     3c2:	c7c1                	beqz	a5,44a <test_sstatus_flags+0xae>
  printf("[TC-003] PASS: sstatus flags verified (SPP=0, SIE=1, SPIE=1).\n");
     3c4:	00001517          	auipc	a0,0x1
     3c8:	43c50513          	addi	a0,a0,1084 # 1800 <malloc+0x574>
     3cc:	609000ef          	jal	11d4 <printf>
}
     3d0:	60a6                	ld	ra,72(sp)
     3d2:	6406                	ld	s0,64(sp)
     3d4:	6161                	addi	sp,sp,80
     3d6:	8082                	ret
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     3d8:	04100693          	li	a3,65
     3dc:	00001617          	auipc	a2,0x1
     3e0:	fa460613          	addi	a2,a2,-92 # 1380 <malloc+0xf4>
     3e4:	00001597          	auipc	a1,0x1
     3e8:	1cc58593          	addi	a1,a1,460 # 15b0 <malloc+0x324>
     3ec:	00001517          	auipc	a0,0x1
     3f0:	fc450513          	addi	a0,a0,-60 # 13b0 <malloc+0x124>
     3f4:	5e1000ef          	jal	11d4 <printf>
     3f8:	4505                	li	a0,1
     3fa:	109000ef          	jal	d02 <exit>
  ASSERT((d.sstatus & (1ULL << 8)) == 0, "SSTATUS_SPP == 0 (entered from U-mode)");
     3fe:	04200693          	li	a3,66
     402:	00001617          	auipc	a2,0x1
     406:	f7e60613          	addi	a2,a2,-130 # 1380 <malloc+0xf4>
     40a:	00001597          	auipc	a1,0x1
     40e:	35e58593          	addi	a1,a1,862 # 1768 <malloc+0x4dc>
     412:	00001517          	auipc	a0,0x1
     416:	f9e50513          	addi	a0,a0,-98 # 13b0 <malloc+0x124>
     41a:	5bb000ef          	jal	11d4 <printf>
     41e:	4505                	li	a0,1
     420:	0e3000ef          	jal	d02 <exit>
  ASSERT((d.sstatus & (1ULL << 1)) != 0, "SSTATUS_SIE == 1 (interrupts enabled in syscall)");
     424:	04300693          	li	a3,67
     428:	00001617          	auipc	a2,0x1
     42c:	f5860613          	addi	a2,a2,-168 # 1380 <malloc+0xf4>
     430:	00001597          	auipc	a1,0x1
     434:	36058593          	addi	a1,a1,864 # 1790 <malloc+0x504>
     438:	00001517          	auipc	a0,0x1
     43c:	f7850513          	addi	a0,a0,-136 # 13b0 <malloc+0x124>
     440:	595000ef          	jal	11d4 <printf>
     444:	4505                	li	a0,1
     446:	0bd000ef          	jal	d02 <exit>
  ASSERT((d.sstatus & (1ULL << 5)) != 0, "SSTATUS_SPIE == 1 (previous U-mode interrupts enabled)");
     44a:	04400693          	li	a3,68
     44e:	00001617          	auipc	a2,0x1
     452:	f3260613          	addi	a2,a2,-206 # 1380 <malloc+0xf4>
     456:	00001597          	auipc	a1,0x1
     45a:	37258593          	addi	a1,a1,882 # 17c8 <malloc+0x53c>
     45e:	00001517          	auipc	a0,0x1
     462:	f5250513          	addi	a0,a0,-174 # 13b0 <malloc+0x124>
     466:	56f000ef          	jal	11d4 <printf>
     46a:	4505                	li	a0,1
     46c:	097000ef          	jal	d02 <exit>

0000000000000470 <test_sie_bits>:
{
     470:	715d                	addi	sp,sp,-80
     472:	e486                	sd	ra,72(sp)
     474:	e0a2                	sd	s0,64(sp)
     476:	0880                	addi	s0,sp,80
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     478:	fb040513          	addi	a0,s0,-80
     47c:	19f000ef          	jal	e1a <csrdump>
     480:	e11d                	bnez	a0,4a6 <test_sie_bits+0x36>
  ASSERT((d.sie & (1ULL << 9)) != 0, "SIE_SEIE (external interrupt enable) set");
     482:	fd043783          	ld	a5,-48(s0)
     486:	2007f713          	andi	a4,a5,512
     48a:	c329                	beqz	a4,4cc <test_sie_bits+0x5c>
  ASSERT((d.sie & (1ULL << 5)) != 0, "SIE_STIE (timer interrupt enable) set");
     48c:	0207f793          	andi	a5,a5,32
     490:	c3ad                	beqz	a5,4f2 <test_sie_bits+0x82>
  printf("[TC-004] PASS: sie supervisor interrupt enable bits (SEIE, STIE) verified.\n");
     492:	00001517          	auipc	a0,0x1
     496:	40650513          	addi	a0,a0,1030 # 1898 <malloc+0x60c>
     49a:	53b000ef          	jal	11d4 <printf>
}
     49e:	60a6                	ld	ra,72(sp)
     4a0:	6406                	ld	s0,64(sp)
     4a2:	6161                	addi	sp,sp,80
     4a4:	8082                	ret
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     4a6:	04c00693          	li	a3,76
     4aa:	00001617          	auipc	a2,0x1
     4ae:	ed660613          	addi	a2,a2,-298 # 1380 <malloc+0xf4>
     4b2:	00001597          	auipc	a1,0x1
     4b6:	0fe58593          	addi	a1,a1,254 # 15b0 <malloc+0x324>
     4ba:	00001517          	auipc	a0,0x1
     4be:	ef650513          	addi	a0,a0,-266 # 13b0 <malloc+0x124>
     4c2:	513000ef          	jal	11d4 <printf>
     4c6:	4505                	li	a0,1
     4c8:	03b000ef          	jal	d02 <exit>
  ASSERT((d.sie & (1ULL << 9)) != 0, "SIE_SEIE (external interrupt enable) set");
     4cc:	04d00693          	li	a3,77
     4d0:	00001617          	auipc	a2,0x1
     4d4:	eb060613          	addi	a2,a2,-336 # 1380 <malloc+0xf4>
     4d8:	00001597          	auipc	a1,0x1
     4dc:	36858593          	addi	a1,a1,872 # 1840 <malloc+0x5b4>
     4e0:	00001517          	auipc	a0,0x1
     4e4:	ed050513          	addi	a0,a0,-304 # 13b0 <malloc+0x124>
     4e8:	4ed000ef          	jal	11d4 <printf>
     4ec:	4505                	li	a0,1
     4ee:	015000ef          	jal	d02 <exit>
  ASSERT((d.sie & (1ULL << 5)) != 0, "SIE_STIE (timer interrupt enable) set");
     4f2:	04e00693          	li	a3,78
     4f6:	00001617          	auipc	a2,0x1
     4fa:	e8a60613          	addi	a2,a2,-374 # 1380 <malloc+0xf4>
     4fe:	00001597          	auipc	a1,0x1
     502:	37258593          	addi	a1,a1,882 # 1870 <malloc+0x5e4>
     506:	00001517          	auipc	a0,0x1
     50a:	eaa50513          	addi	a0,a0,-342 # 13b0 <malloc+0x124>
     50e:	4c7000ef          	jal	11d4 <printf>
     512:	4505                	li	a0,1
     514:	7ee000ef          	jal	d02 <exit>

0000000000000518 <test_stvec_and_sepc>:
{
     518:	715d                	addi	sp,sp,-80
     51a:	e486                	sd	ra,72(sp)
     51c:	e0a2                	sd	s0,64(sp)
     51e:	0880                	addi	s0,sp,80
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     520:	fb040513          	addi	a0,s0,-80
     524:	0f7000ef          	jal	e1a <csrdump>
     528:	ed0d                	bnez	a0,562 <test_stvec_and_sepc+0x4a>
  ASSERT(d.stvec >= 0x80000000ULL, "stvec points to kernelvec >= KERNBASE");
     52a:	fe843783          	ld	a5,-24(s0)
     52e:	80000737          	lui	a4,0x80000
     532:	fff74713          	not	a4,a4
     536:	04f77963          	bgeu	a4,a5,588 <test_stvec_and_sepc+0x70>
  ASSERT((d.stvec & 0x3ULL) == 0, "stvec 4-byte aligned in direct mode");
     53a:	8b8d                	andi	a5,a5,3
     53c:	ebad                	bnez	a5,5ae <test_stvec_and_sepc+0x96>
  ASSERT(d.sepc > 0 && d.sepc < (1ULL << 38), "sepc points inside valid user VA < MAXVA");
     53e:	fe043703          	ld	a4,-32(s0)
     542:	177d                	addi	a4,a4,-1 # ffffffff7fffffff <base+0xffffffff7fffcfef>
     544:	f80007b7          	lui	a5,0xf8000
     548:	83e9                	srli	a5,a5,0x1a
     54a:	08e7e563          	bltu	a5,a4,5d4 <test_stvec_and_sepc+0xbc>
  printf("[TC-005] PASS: stvec (kernel trap vector) and sepc (user PC) plausibility verified.\n");
     54e:	00001517          	auipc	a0,0x1
     552:	41a50513          	addi	a0,a0,1050 # 1968 <malloc+0x6dc>
     556:	47f000ef          	jal	11d4 <printf>
}
     55a:	60a6                	ld	ra,72(sp)
     55c:	6406                	ld	s0,64(sp)
     55e:	6161                	addi	sp,sp,80
     560:	8082                	ret
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     562:	05600693          	li	a3,86
     566:	00001617          	auipc	a2,0x1
     56a:	e1a60613          	addi	a2,a2,-486 # 1380 <malloc+0xf4>
     56e:	00001597          	auipc	a1,0x1
     572:	04258593          	addi	a1,a1,66 # 15b0 <malloc+0x324>
     576:	00001517          	auipc	a0,0x1
     57a:	e3a50513          	addi	a0,a0,-454 # 13b0 <malloc+0x124>
     57e:	457000ef          	jal	11d4 <printf>
     582:	4505                	li	a0,1
     584:	77e000ef          	jal	d02 <exit>
  ASSERT(d.stvec >= 0x80000000ULL, "stvec points to kernelvec >= KERNBASE");
     588:	05700693          	li	a3,87
     58c:	00001617          	auipc	a2,0x1
     590:	df460613          	addi	a2,a2,-524 # 1380 <malloc+0xf4>
     594:	00001597          	auipc	a1,0x1
     598:	35458593          	addi	a1,a1,852 # 18e8 <malloc+0x65c>
     59c:	00001517          	auipc	a0,0x1
     5a0:	e1450513          	addi	a0,a0,-492 # 13b0 <malloc+0x124>
     5a4:	431000ef          	jal	11d4 <printf>
     5a8:	4505                	li	a0,1
     5aa:	758000ef          	jal	d02 <exit>
  ASSERT((d.stvec & 0x3ULL) == 0, "stvec 4-byte aligned in direct mode");
     5ae:	05800693          	li	a3,88
     5b2:	00001617          	auipc	a2,0x1
     5b6:	dce60613          	addi	a2,a2,-562 # 1380 <malloc+0xf4>
     5ba:	00001597          	auipc	a1,0x1
     5be:	35658593          	addi	a1,a1,854 # 1910 <malloc+0x684>
     5c2:	00001517          	auipc	a0,0x1
     5c6:	dee50513          	addi	a0,a0,-530 # 13b0 <malloc+0x124>
     5ca:	40b000ef          	jal	11d4 <printf>
     5ce:	4505                	li	a0,1
     5d0:	732000ef          	jal	d02 <exit>
  ASSERT(d.sepc > 0 && d.sepc < (1ULL << 38), "sepc points inside valid user VA < MAXVA");
     5d4:	05900693          	li	a3,89
     5d8:	00001617          	auipc	a2,0x1
     5dc:	da860613          	addi	a2,a2,-600 # 1380 <malloc+0xf4>
     5e0:	00001597          	auipc	a1,0x1
     5e4:	35858593          	addi	a1,a1,856 # 1938 <malloc+0x6ac>
     5e8:	00001517          	auipc	a0,0x1
     5ec:	dc850513          	addi	a0,a0,-568 # 13b0 <malloc+0x124>
     5f0:	3e5000ef          	jal	11d4 <printf>
     5f4:	4505                	li	a0,1
     5f6:	70c000ef          	jal	d02 <exit>

00000000000005fa <test_scause_and_stval>:
{
     5fa:	715d                	addi	sp,sp,-80
     5fc:	e486                	sd	ra,72(sp)
     5fe:	e0a2                	sd	s0,64(sp)
     600:	0880                	addi	s0,sp,80
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     602:	fb040513          	addi	a0,s0,-80
     606:	015000ef          	jal	e1a <csrdump>
     60a:	e915                	bnez	a0,63e <test_scause_and_stval+0x44>
  ASSERT(d.scause == 8ULL || ((d.scause >> 63) == 1ULL),
     60c:	fc043583          	ld	a1,-64(s0)
     610:	47a1                	li	a5,8
     612:	00f58463          	beq	a1,a5,61a <test_scause_and_stval+0x20>
     616:	0405d763          	bgez	a1,664 <test_scause_and_stval+0x6a>
  printf("  [CSRDUMP] scause=0x%lx stval=0x%lx\n", d.scause, d.stval);
     61a:	fc843603          	ld	a2,-56(s0)
     61e:	00001517          	auipc	a0,0x1
     622:	3e250513          	addi	a0,a0,994 # 1a00 <malloc+0x774>
     626:	3af000ef          	jal	11d4 <printf>
  printf("[TC-006] PASS: scause and stval read safely in S-mode with valid trap cause.\n");
     62a:	00001517          	auipc	a0,0x1
     62e:	3fe50513          	addi	a0,a0,1022 # 1a28 <malloc+0x79c>
     632:	3a3000ef          	jal	11d4 <printf>
}
     636:	60a6                	ld	ra,72(sp)
     638:	6406                	ld	s0,64(sp)
     63a:	6161                	addi	sp,sp,80
     63c:	8082                	ret
  ASSERT(csrdump(&d) == 0, "csrdump(&d) succeeds");
     63e:	06100693          	li	a3,97
     642:	00001617          	auipc	a2,0x1
     646:	d3e60613          	addi	a2,a2,-706 # 1380 <malloc+0xf4>
     64a:	00001597          	auipc	a1,0x1
     64e:	f6658593          	addi	a1,a1,-154 # 15b0 <malloc+0x324>
     652:	00001517          	auipc	a0,0x1
     656:	d5e50513          	addi	a0,a0,-674 # 13b0 <malloc+0x124>
     65a:	37b000ef          	jal	11d4 <printf>
     65e:	4505                	li	a0,1
     660:	6a2000ef          	jal	d02 <exit>
  ASSERT(d.scause == 8ULL || ((d.scause >> 63) == 1ULL),
     664:	06200693          	li	a3,98
     668:	00001617          	auipc	a2,0x1
     66c:	d1860613          	addi	a2,a2,-744 # 1380 <malloc+0xf4>
     670:	00001597          	auipc	a1,0x1
     674:	35058593          	addi	a1,a1,848 # 19c0 <malloc+0x734>
     678:	00001517          	auipc	a0,0x1
     67c:	d3850513          	addi	a0,a0,-712 # 13b0 <malloc+0x124>
     680:	355000ef          	jal	11d4 <printf>
     684:	4505                	li	a0,1
     686:	67c000ef          	jal	d02 <exit>

000000000000068a <test_nondestructive_reads>:
{
     68a:	7175                	addi	sp,sp,-144
     68c:	e506                	sd	ra,136(sp)
     68e:	e122                	sd	s0,128(sp)
     690:	0900                	addi	s0,sp,144
  ASSERT(csrdump(&d1) == 0, "first csrdump succeeds");
     692:	fb040513          	addi	a0,s0,-80
     696:	784000ef          	jal	e1a <csrdump>
     69a:	ed29                	bnez	a0,6f4 <test_nondestructive_reads+0x6a>
  ASSERT(csrdump(&d2) == 0, "second csrdump succeeds");
     69c:	f7040513          	addi	a0,s0,-144
     6a0:	77a000ef          	jal	e1a <csrdump>
     6a4:	e93d                	bnez	a0,71a <test_nondestructive_reads+0x90>
  ASSERT(d1.satp == d2.satp, "satp unchanged across csrdump calls");
     6a6:	fb843703          	ld	a4,-72(s0)
     6aa:	f7843783          	ld	a5,-136(s0)
     6ae:	08f71963          	bne	a4,a5,740 <test_nondestructive_reads+0xb6>
  ASSERT(d1.sie == d2.sie, "sie unchanged across csrdump calls");
     6b2:	fd043703          	ld	a4,-48(s0)
     6b6:	f9043783          	ld	a5,-112(s0)
     6ba:	0af71663          	bne	a4,a5,766 <test_nondestructive_reads+0xdc>
  ASSERT(d1.stvec == d2.stvec, "stvec unchanged across csrdump calls");
     6be:	fe843703          	ld	a4,-24(s0)
     6c2:	fa843783          	ld	a5,-88(s0)
     6c6:	0cf71363          	bne	a4,a5,78c <test_nondestructive_reads+0x102>
  ASSERT(d1.sepc == d2.sepc && d1.sepc > 0 && d1.sepc < (1ULL << 38),
     6ca:	fe043783          	ld	a5,-32(s0)
     6ce:	fa043703          	ld	a4,-96(s0)
     6d2:	0ef71063          	bne	a4,a5,7b2 <test_nondestructive_reads+0x128>
     6d6:	17fd                	addi	a5,a5,-1 # fffffffff7ffffff <base+0xfffffffff7ffcfef>
     6d8:	577d                	li	a4,-1
     6da:	8369                	srli	a4,a4,0x1a
     6dc:	0ce7fb63          	bgeu	a5,a4,7b2 <test_nondestructive_reads+0x128>
  printf("[TC-007] PASS: Consecutive csrdump() calls are non-destructive and consistent.\n");
     6e0:	00001517          	auipc	a0,0x1
     6e4:	47050513          	addi	a0,a0,1136 # 1b50 <malloc+0x8c4>
     6e8:	2ed000ef          	jal	11d4 <printf>
}
     6ec:	60aa                	ld	ra,136(sp)
     6ee:	640a                	ld	s0,128(sp)
     6f0:	6149                	addi	sp,sp,144
     6f2:	8082                	ret
  ASSERT(csrdump(&d1) == 0, "first csrdump succeeds");
     6f4:	06c00693          	li	a3,108
     6f8:	00001617          	auipc	a2,0x1
     6fc:	c8860613          	addi	a2,a2,-888 # 1380 <malloc+0xf4>
     700:	00001597          	auipc	a1,0x1
     704:	37858593          	addi	a1,a1,888 # 1a78 <malloc+0x7ec>
     708:	00001517          	auipc	a0,0x1
     70c:	ca850513          	addi	a0,a0,-856 # 13b0 <malloc+0x124>
     710:	2c5000ef          	jal	11d4 <printf>
     714:	4505                	li	a0,1
     716:	5ec000ef          	jal	d02 <exit>
  ASSERT(csrdump(&d2) == 0, "second csrdump succeeds");
     71a:	06d00693          	li	a3,109
     71e:	00001617          	auipc	a2,0x1
     722:	c6260613          	addi	a2,a2,-926 # 1380 <malloc+0xf4>
     726:	00001597          	auipc	a1,0x1
     72a:	36a58593          	addi	a1,a1,874 # 1a90 <malloc+0x804>
     72e:	00001517          	auipc	a0,0x1
     732:	c8250513          	addi	a0,a0,-894 # 13b0 <malloc+0x124>
     736:	29f000ef          	jal	11d4 <printf>
     73a:	4505                	li	a0,1
     73c:	5c6000ef          	jal	d02 <exit>
  ASSERT(d1.satp == d2.satp, "satp unchanged across csrdump calls");
     740:	06f00693          	li	a3,111
     744:	00001617          	auipc	a2,0x1
     748:	c3c60613          	addi	a2,a2,-964 # 1380 <malloc+0xf4>
     74c:	00001597          	auipc	a1,0x1
     750:	35c58593          	addi	a1,a1,860 # 1aa8 <malloc+0x81c>
     754:	00001517          	auipc	a0,0x1
     758:	c5c50513          	addi	a0,a0,-932 # 13b0 <malloc+0x124>
     75c:	279000ef          	jal	11d4 <printf>
     760:	4505                	li	a0,1
     762:	5a0000ef          	jal	d02 <exit>
  ASSERT(d1.sie == d2.sie, "sie unchanged across csrdump calls");
     766:	07000693          	li	a3,112
     76a:	00001617          	auipc	a2,0x1
     76e:	c1660613          	addi	a2,a2,-1002 # 1380 <malloc+0xf4>
     772:	00001597          	auipc	a1,0x1
     776:	35e58593          	addi	a1,a1,862 # 1ad0 <malloc+0x844>
     77a:	00001517          	auipc	a0,0x1
     77e:	c3650513          	addi	a0,a0,-970 # 13b0 <malloc+0x124>
     782:	253000ef          	jal	11d4 <printf>
     786:	4505                	li	a0,1
     788:	57a000ef          	jal	d02 <exit>
  ASSERT(d1.stvec == d2.stvec, "stvec unchanged across csrdump calls");
     78c:	07100693          	li	a3,113
     790:	00001617          	auipc	a2,0x1
     794:	bf060613          	addi	a2,a2,-1040 # 1380 <malloc+0xf4>
     798:	00001597          	auipc	a1,0x1
     79c:	36058593          	addi	a1,a1,864 # 1af8 <malloc+0x86c>
     7a0:	00001517          	auipc	a0,0x1
     7a4:	c1050513          	addi	a0,a0,-1008 # 13b0 <malloc+0x124>
     7a8:	22d000ef          	jal	11d4 <printf>
     7ac:	4505                	li	a0,1
     7ae:	554000ef          	jal	d02 <exit>
  ASSERT(d1.sepc == d2.sepc && d1.sepc > 0 && d1.sepc < (1ULL << 38),
     7b2:	07200693          	li	a3,114
     7b6:	00001617          	auipc	a2,0x1
     7ba:	bca60613          	addi	a2,a2,-1078 # 1380 <malloc+0xf4>
     7be:	00001597          	auipc	a1,0x1
     7c2:	36258593          	addi	a1,a1,866 # 1b20 <malloc+0x894>
     7c6:	00001517          	auipc	a0,0x1
     7ca:	bea50513          	addi	a0,a0,-1046 # 13b0 <malloc+0x124>
     7ce:	207000ef          	jal	11d4 <printf>
     7d2:	4505                	li	a0,1
     7d4:	52e000ef          	jal	d02 <exit>

00000000000007d8 <test_smp_multiprocess>:
{
     7d8:	7135                	addi	sp,sp,-160
     7da:	ed06                	sd	ra,152(sp)
     7dc:	e922                	sd	s0,144(sp)
     7de:	e526                	sd	s1,136(sp)
     7e0:	e14a                	sd	s2,128(sp)
     7e2:	1100                	addi	s0,sp,160
  ASSERT(csrdump(&parent_csr) == 0, "parent csrdump succeeds");
     7e4:	fa040513          	addi	a0,s0,-96
     7e8:	632000ef          	jal	e1a <csrdump>
     7ec:	448d                	li	s1,3
     7ee:	e521                	bnez	a0,836 <test_smp_multiprocess+0x5e>
    int pid = fork();
     7f0:	50a000ef          	jal	cfa <fork>
    ASSERT(pid >= 0, "fork worker");
     7f4:	06054463          	bltz	a0,85c <test_smp_multiprocess+0x84>
    if (pid == 0) {
     7f8:	c549                	beqz	a0,882 <test_smp_multiprocess+0xaa>
  for (int w = 0; w < 3; w++) {
     7fa:	34fd                	addiw	s1,s1,-1
     7fc:	f8f5                	bnez	s1,7f0 <test_smp_multiprocess+0x18>
     7fe:	448d                	li	s1,3
    int pid = wait(&st);
     800:	f6040913          	addi	s2,s0,-160
    int st = 0;
     804:	f6042023          	sw	zero,-160(s0)
    int pid = wait(&st);
     808:	854a                	mv	a0,s2
     80a:	500000ef          	jal	d0a <wait>
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
     80e:	14a05463          	blez	a0,956 <test_smp_multiprocess+0x17e>
     812:	f6042783          	lw	a5,-160(s0)
     816:	14079063          	bnez	a5,956 <test_smp_multiprocess+0x17e>
  for (int w = 0; w < 3; w++) {
     81a:	34fd                	addiw	s1,s1,-1
     81c:	f4e5                	bnez	s1,804 <test_smp_multiprocess+0x2c>
  printf("[TC-008] PASS: Multi-process SMP csrdump() execution verified across 3 workers.\n");
     81e:	00001517          	auipc	a0,0x1
     822:	44250513          	addi	a0,a0,1090 # 1c60 <malloc+0x9d4>
     826:	1af000ef          	jal	11d4 <printf>
}
     82a:	60ea                	ld	ra,152(sp)
     82c:	644a                	ld	s0,144(sp)
     82e:	64aa                	ld	s1,136(sp)
     830:	690a                	ld	s2,128(sp)
     832:	610d                	addi	sp,sp,160
     834:	8082                	ret
  ASSERT(csrdump(&parent_csr) == 0, "parent csrdump succeeds");
     836:	07b00693          	li	a3,123
     83a:	00001617          	auipc	a2,0x1
     83e:	b4660613          	addi	a2,a2,-1210 # 1380 <malloc+0xf4>
     842:	00001597          	auipc	a1,0x1
     846:	35e58593          	addi	a1,a1,862 # 1ba0 <malloc+0x914>
     84a:	00001517          	auipc	a0,0x1
     84e:	b6650513          	addi	a0,a0,-1178 # 13b0 <malloc+0x124>
     852:	183000ef          	jal	11d4 <printf>
     856:	4505                	li	a0,1
     858:	4aa000ef          	jal	d02 <exit>
    ASSERT(pid >= 0, "fork worker");
     85c:	07f00693          	li	a3,127
     860:	00001617          	auipc	a2,0x1
     864:	b2060613          	addi	a2,a2,-1248 # 1380 <malloc+0xf4>
     868:	00001597          	auipc	a1,0x1
     86c:	35058593          	addi	a1,a1,848 # 1bb8 <malloc+0x92c>
     870:	00001517          	auipc	a0,0x1
     874:	b4050513          	addi	a0,a0,-1216 # 13b0 <malloc+0x124>
     878:	15d000ef          	jal	11d4 <printf>
     87c:	4505                	li	a0,1
     87e:	484000ef          	jal	d02 <exit>
     882:	44a9                	li	s1,10
        ASSERT(csrdump(&child_csr) == 0, "child csrdump succeeds");
     884:	f6040913          	addi	s2,s0,-160
     888:	854a                	mv	a0,s2
     88a:	590000ef          	jal	e1a <csrdump>
     88e:	e905                	bnez	a0,8be <test_smp_multiprocess+0xe6>
        ASSERT(child_csr.satp == parent_csr.satp, "child shares kernel satp in S-mode");
     890:	f6843703          	ld	a4,-152(s0)
     894:	fa843783          	ld	a5,-88(s0)
     898:	04f71663          	bne	a4,a5,8e4 <test_smp_multiprocess+0x10c>
        ASSERT(child_csr.sie == parent_csr.sie, "child sees identical sie");
     89c:	f8043703          	ld	a4,-128(s0)
     8a0:	fc043783          	ld	a5,-64(s0)
     8a4:	06f71363          	bne	a4,a5,90a <test_smp_multiprocess+0x132>
        ASSERT(child_csr.stvec == parent_csr.stvec, "child sees identical stvec");
     8a8:	f9843703          	ld	a4,-104(s0)
     8ac:	fd843783          	ld	a5,-40(s0)
     8b0:	08f71063          	bne	a4,a5,930 <test_smp_multiprocess+0x158>
      for (int i = 0; i < 10; i++) {
     8b4:	34fd                	addiw	s1,s1,-1
     8b6:	f8e9                	bnez	s1,888 <test_smp_multiprocess+0xb0>
      exit(0);
     8b8:	4501                	li	a0,0
     8ba:	448000ef          	jal	d02 <exit>
        ASSERT(csrdump(&child_csr) == 0, "child csrdump succeeds");
     8be:	08300693          	li	a3,131
     8c2:	00001617          	auipc	a2,0x1
     8c6:	abe60613          	addi	a2,a2,-1346 # 1380 <malloc+0xf4>
     8ca:	00001597          	auipc	a1,0x1
     8ce:	2fe58593          	addi	a1,a1,766 # 1bc8 <malloc+0x93c>
     8d2:	00001517          	auipc	a0,0x1
     8d6:	ade50513          	addi	a0,a0,-1314 # 13b0 <malloc+0x124>
     8da:	0fb000ef          	jal	11d4 <printf>
     8de:	4505                	li	a0,1
     8e0:	422000ef          	jal	d02 <exit>
        ASSERT(child_csr.satp == parent_csr.satp, "child shares kernel satp in S-mode");
     8e4:	08400693          	li	a3,132
     8e8:	00001617          	auipc	a2,0x1
     8ec:	a9860613          	addi	a2,a2,-1384 # 1380 <malloc+0xf4>
     8f0:	00001597          	auipc	a1,0x1
     8f4:	2f058593          	addi	a1,a1,752 # 1be0 <malloc+0x954>
     8f8:	00001517          	auipc	a0,0x1
     8fc:	ab850513          	addi	a0,a0,-1352 # 13b0 <malloc+0x124>
     900:	0d5000ef          	jal	11d4 <printf>
     904:	4505                	li	a0,1
     906:	3fc000ef          	jal	d02 <exit>
        ASSERT(child_csr.sie == parent_csr.sie, "child sees identical sie");
     90a:	08500693          	li	a3,133
     90e:	00001617          	auipc	a2,0x1
     912:	a7260613          	addi	a2,a2,-1422 # 1380 <malloc+0xf4>
     916:	00001597          	auipc	a1,0x1
     91a:	2f258593          	addi	a1,a1,754 # 1c08 <malloc+0x97c>
     91e:	00001517          	auipc	a0,0x1
     922:	a9250513          	addi	a0,a0,-1390 # 13b0 <malloc+0x124>
     926:	0af000ef          	jal	11d4 <printf>
     92a:	4505                	li	a0,1
     92c:	3d6000ef          	jal	d02 <exit>
        ASSERT(child_csr.stvec == parent_csr.stvec, "child sees identical stvec");
     930:	08600693          	li	a3,134
     934:	00001617          	auipc	a2,0x1
     938:	a4c60613          	addi	a2,a2,-1460 # 1380 <malloc+0xf4>
     93c:	00001597          	auipc	a1,0x1
     940:	2ec58593          	addi	a1,a1,748 # 1c28 <malloc+0x99c>
     944:	00001517          	auipc	a0,0x1
     948:	a6c50513          	addi	a0,a0,-1428 # 13b0 <malloc+0x124>
     94c:	089000ef          	jal	11d4 <printf>
     950:	4505                	li	a0,1
     952:	3b0000ef          	jal	d02 <exit>
    ASSERT(pid > 0 && st == 0, "worker exited cleanly");
     956:	08f00693          	li	a3,143
     95a:	00001617          	auipc	a2,0x1
     95e:	a2660613          	addi	a2,a2,-1498 # 1380 <malloc+0xf4>
     962:	00001597          	auipc	a1,0x1
     966:	2e658593          	addi	a1,a1,742 # 1c48 <malloc+0x9bc>
     96a:	00001517          	auipc	a0,0x1
     96e:	a4650513          	addi	a0,a0,-1466 # 13b0 <malloc+0x124>
     972:	063000ef          	jal	11d4 <printf>
     976:	4505                	li	a0,1
     978:	38a000ef          	jal	d02 <exit>

000000000000097c <test_null_pointer>:
{
     97c:	715d                	addi	sp,sp,-80
     97e:	e486                	sd	ra,72(sp)
     980:	e0a2                	sd	s0,64(sp)
     982:	0880                	addi	s0,sp,80
  int rc = csrdump((struct csr_dump *)0);
     984:	4501                	li	a0,0
     986:	494000ef          	jal	e1a <csrdump>
  ASSERT(rc == -1, "csrdump(0) returns -1");
     98a:	57fd                	li	a5,-1
     98c:	02f51163          	bne	a0,a5,9ae <test_null_pointer+0x32>
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after NULL test");
     990:	fb040513          	addi	a0,s0,-80
     994:	486000ef          	jal	e1a <csrdump>
     998:	ed15                	bnez	a0,9d4 <test_null_pointer+0x58>
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
     99a:	00001517          	auipc	a0,0x1
     99e:	36e50513          	addi	a0,a0,878 # 1d08 <malloc+0xa7c>
     9a2:	033000ef          	jal	11d4 <printf>
}
     9a6:	60a6                	ld	ra,72(sp)
     9a8:	6406                	ld	s0,64(sp)
     9aa:	6161                	addi	sp,sp,80
     9ac:	8082                	ret
  ASSERT(rc == -1, "csrdump(0) returns -1");
     9ae:	09900693          	li	a3,153
     9b2:	00001617          	auipc	a2,0x1
     9b6:	9ce60613          	addi	a2,a2,-1586 # 1380 <malloc+0xf4>
     9ba:	00001597          	auipc	a1,0x1
     9be:	2fe58593          	addi	a1,a1,766 # 1cb8 <malloc+0xa2c>
     9c2:	00001517          	auipc	a0,0x1
     9c6:	9ee50513          	addi	a0,a0,-1554 # 13b0 <malloc+0x124>
     9ca:	00b000ef          	jal	11d4 <printf>
     9ce:	4505                	li	a0,1
     9d0:	332000ef          	jal	d02 <exit>
  ASSERT(csrdump(&valid_d) == 0, "valid csrdump(&valid_d) succeeds after NULL test");
     9d4:	09c00693          	li	a3,156
     9d8:	00001617          	auipc	a2,0x1
     9dc:	9a860613          	addi	a2,a2,-1624 # 1380 <malloc+0xf4>
     9e0:	00001597          	auipc	a1,0x1
     9e4:	2f058593          	addi	a1,a1,752 # 1cd0 <malloc+0xa44>
     9e8:	00001517          	auipc	a0,0x1
     9ec:	9c850513          	addi	a0,a0,-1592 # 13b0 <malloc+0x124>
     9f0:	7e4000ef          	jal	11d4 <printf>
     9f4:	4505                	li	a0,1
     9f6:	30c000ef          	jal	d02 <exit>

00000000000009fa <main>:

int
main(int argc, char *argv[])
{
     9fa:	1141                	addi	sp,sp,-16
     9fc:	e406                	sd	ra,8(sp)
     9fe:	e022                	sd	s0,0(sp)
     a00:	0800                	addi	s0,sp,16
  printf("=== RUNNING MODULE 9 TEST SUITE (csrdump) ===\n");
     a02:	00001517          	auipc	a0,0x1
     a06:	33e50513          	addi	a0,a0,830 # 1d40 <malloc+0xab4>
     a0a:	7ca000ef          	jal	11d4 <printf>

  test_syscall_wiring();
     a0e:	f7cff0ef          	jal	18a <test_syscall_wiring>
  test_basic_csrdump();
     a12:	fd4ff0ef          	jal	1e6 <test_basic_csrdump>
  test_satp_sv39();
     a16:	8b5ff0ef          	jal	2ca <test_satp_sv39>
  test_sstatus_flags();
     a1a:	983ff0ef          	jal	39c <test_sstatus_flags>
  test_sie_bits();
     a1e:	a53ff0ef          	jal	470 <test_sie_bits>
  test_stvec_and_sepc();
     a22:	af7ff0ef          	jal	518 <test_stvec_and_sepc>
  test_scause_and_stval();
     a26:	bd5ff0ef          	jal	5fa <test_scause_and_stval>
  test_nondestructive_reads();
     a2a:	c61ff0ef          	jal	68a <test_nondestructive_reads>
  test_smp_multiprocess();
     a2e:	dabff0ef          	jal	7d8 <test_smp_multiprocess>
  test_null_pointer();
     a32:	f4bff0ef          	jal	97c <test_null_pointer>
  test_invalid_pointers();
     a36:	dcaff0ef          	jal	0 <test_invalid_pointers>

  printf("=== ALL MODULE 9 TESTS PASSED ===\n");
     a3a:	00001517          	auipc	a0,0x1
     a3e:	33650513          	addi	a0,a0,822 # 1d70 <malloc+0xae4>
     a42:	792000ef          	jal	11d4 <printf>
  exit(0);
     a46:	4501                	li	a0,0
     a48:	2ba000ef          	jal	d02 <exit>

0000000000000a4c <start>:
//
// wrapper so that it's OK if main() does not call exit().
//
void
start(int argc, char **argv)
{
     a4c:	1141                	addi	sp,sp,-16
     a4e:	e406                	sd	ra,8(sp)
     a50:	e022                	sd	s0,0(sp)
     a52:	0800                	addi	s0,sp,16
  int r;
  extern int main(int argc, char **argv);
  r = main(argc, argv);
     a54:	fa7ff0ef          	jal	9fa <main>
  exit(r);
     a58:	2aa000ef          	jal	d02 <exit>

0000000000000a5c <strcpy>:
}

char *
strcpy(char *s, const char *t)
{
     a5c:	1141                	addi	sp,sp,-16
     a5e:	e406                	sd	ra,8(sp)
     a60:	e022                	sd	s0,0(sp)
     a62:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while ((*s++ = *t++) != 0)
     a64:	87aa                	mv	a5,a0
     a66:	0585                	addi	a1,a1,1
     a68:	0785                	addi	a5,a5,1
     a6a:	fff5c703          	lbu	a4,-1(a1)
     a6e:	fee78fa3          	sb	a4,-1(a5)
     a72:	fb75                	bnez	a4,a66 <strcpy+0xa>
    ;
  return os;
}
     a74:	60a2                	ld	ra,8(sp)
     a76:	6402                	ld	s0,0(sp)
     a78:	0141                	addi	sp,sp,16
     a7a:	8082                	ret

0000000000000a7c <strcmp>:

int
strcmp(const char *p, const char *q)
{
     a7c:	1141                	addi	sp,sp,-16
     a7e:	e406                	sd	ra,8(sp)
     a80:	e022                	sd	s0,0(sp)
     a82:	0800                	addi	s0,sp,16
  while (*p && *p == *q)
     a84:	00054783          	lbu	a5,0(a0)
     a88:	cb91                	beqz	a5,a9c <strcmp+0x20>
     a8a:	0005c703          	lbu	a4,0(a1)
     a8e:	00f71763          	bne	a4,a5,a9c <strcmp+0x20>
    p++, q++;
     a92:	0505                	addi	a0,a0,1
     a94:	0585                	addi	a1,a1,1
  while (*p && *p == *q)
     a96:	00054783          	lbu	a5,0(a0)
     a9a:	fbe5                	bnez	a5,a8a <strcmp+0xe>
  return (uchar)*p - (uchar)*q;
     a9c:	0005c503          	lbu	a0,0(a1)
}
     aa0:	40a7853b          	subw	a0,a5,a0
     aa4:	60a2                	ld	ra,8(sp)
     aa6:	6402                	ld	s0,0(sp)
     aa8:	0141                	addi	sp,sp,16
     aaa:	8082                	ret

0000000000000aac <strlen>:

uint
strlen(const char *s)
{
     aac:	1141                	addi	sp,sp,-16
     aae:	e406                	sd	ra,8(sp)
     ab0:	e022                	sd	s0,0(sp)
     ab2:	0800                	addi	s0,sp,16
  int n;

  for (n = 0; s[n]; n++)
     ab4:	00054783          	lbu	a5,0(a0)
     ab8:	cf91                	beqz	a5,ad4 <strlen+0x28>
     aba:	00150793          	addi	a5,a0,1
     abe:	86be                	mv	a3,a5
     ac0:	0785                	addi	a5,a5,1
     ac2:	fff7c703          	lbu	a4,-1(a5)
     ac6:	ff65                	bnez	a4,abe <strlen+0x12>
     ac8:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
     acc:	60a2                	ld	ra,8(sp)
     ace:	6402                	ld	s0,0(sp)
     ad0:	0141                	addi	sp,sp,16
     ad2:	8082                	ret
  for (n = 0; s[n]; n++)
     ad4:	4501                	li	a0,0
     ad6:	bfdd                	j	acc <strlen+0x20>

0000000000000ad8 <memset>:

void *
memset(void *dst, int c, uint n)
{
     ad8:	1141                	addi	sp,sp,-16
     ada:	e406                	sd	ra,8(sp)
     adc:	e022                	sd	s0,0(sp)
     ade:	0800                	addi	s0,sp,16
  char *cdst = (char *)dst;
  int i;
  for (i = 0; i < n; i++) {
     ae0:	ca19                	beqz	a2,af6 <memset+0x1e>
     ae2:	87aa                	mv	a5,a0
     ae4:	1602                	slli	a2,a2,0x20
     ae6:	9201                	srli	a2,a2,0x20
     ae8:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
     aec:	00b78023          	sb	a1,0(a5)
  for (i = 0; i < n; i++) {
     af0:	0785                	addi	a5,a5,1
     af2:	fee79de3          	bne	a5,a4,aec <memset+0x14>
  }
  return dst;
}
     af6:	60a2                	ld	ra,8(sp)
     af8:	6402                	ld	s0,0(sp)
     afa:	0141                	addi	sp,sp,16
     afc:	8082                	ret

0000000000000afe <strchr>:

char *
strchr(const char *s, char c)
{
     afe:	1141                	addi	sp,sp,-16
     b00:	e406                	sd	ra,8(sp)
     b02:	e022                	sd	s0,0(sp)
     b04:	0800                	addi	s0,sp,16
  for (; *s; s++)
     b06:	00054783          	lbu	a5,0(a0)
     b0a:	cf81                	beqz	a5,b22 <strchr+0x24>
    if (*s == c)
     b0c:	00f58763          	beq	a1,a5,b1a <strchr+0x1c>
  for (; *s; s++)
     b10:	0505                	addi	a0,a0,1
     b12:	00054783          	lbu	a5,0(a0)
     b16:	fbfd                	bnez	a5,b0c <strchr+0xe>
      return (char *)s;
  return 0;
     b18:	4501                	li	a0,0
}
     b1a:	60a2                	ld	ra,8(sp)
     b1c:	6402                	ld	s0,0(sp)
     b1e:	0141                	addi	sp,sp,16
     b20:	8082                	ret
  return 0;
     b22:	4501                	li	a0,0
     b24:	bfdd                	j	b1a <strchr+0x1c>

0000000000000b26 <gets>:

char *
gets(char *buf, int max)
{
     b26:	711d                	addi	sp,sp,-96
     b28:	ec86                	sd	ra,88(sp)
     b2a:	e8a2                	sd	s0,80(sp)
     b2c:	e4a6                	sd	s1,72(sp)
     b2e:	e0ca                	sd	s2,64(sp)
     b30:	fc4e                	sd	s3,56(sp)
     b32:	f852                	sd	s4,48(sp)
     b34:	f456                	sd	s5,40(sp)
     b36:	f05a                	sd	s6,32(sp)
     b38:	ec5e                	sd	s7,24(sp)
     b3a:	e862                	sd	s8,16(sp)
     b3c:	1080                	addi	s0,sp,96
     b3e:	8baa                	mv	s7,a0
     b40:	8a2e                	mv	s4,a1
  int i, cc;
  char c;

  for (i = 0; i + 1 < max;) {
     b42:	892a                	mv	s2,a0
     b44:	4481                	li	s1,0
    cc = read(0, &c, 1);
     b46:	faf40b13          	addi	s6,s0,-81
     b4a:	4a85                	li	s5,1
  for (i = 0; i + 1 < max;) {
     b4c:	8c26                	mv	s8,s1
     b4e:	0014899b          	addiw	s3,s1,1
     b52:	84ce                	mv	s1,s3
     b54:	0349d463          	bge	s3,s4,b7c <gets+0x56>
    cc = read(0, &c, 1);
     b58:	8656                	mv	a2,s5
     b5a:	85da                	mv	a1,s6
     b5c:	4501                	li	a0,0
     b5e:	1bc000ef          	jal	d1a <read>
    if (cc < 1)
     b62:	00a05d63          	blez	a0,b7c <gets+0x56>
      break;
    buf[i++] = c;
     b66:	faf44783          	lbu	a5,-81(s0)
     b6a:	00f90023          	sb	a5,0(s2)
    if (c == '\n' || c == '\r')
     b6e:	0905                	addi	s2,s2,1
     b70:	ff678713          	addi	a4,a5,-10
     b74:	c319                	beqz	a4,b7a <gets+0x54>
     b76:	17cd                	addi	a5,a5,-13
     b78:	fbf1                	bnez	a5,b4c <gets+0x26>
    buf[i++] = c;
     b7a:	8c4e                	mv	s8,s3
      break;
  }
  buf[i] = '\0';
     b7c:	9c5e                	add	s8,s8,s7
     b7e:	000c0023          	sb	zero,0(s8)
  return buf;
}
     b82:	855e                	mv	a0,s7
     b84:	60e6                	ld	ra,88(sp)
     b86:	6446                	ld	s0,80(sp)
     b88:	64a6                	ld	s1,72(sp)
     b8a:	6906                	ld	s2,64(sp)
     b8c:	79e2                	ld	s3,56(sp)
     b8e:	7a42                	ld	s4,48(sp)
     b90:	7aa2                	ld	s5,40(sp)
     b92:	7b02                	ld	s6,32(sp)
     b94:	6be2                	ld	s7,24(sp)
     b96:	6c42                	ld	s8,16(sp)
     b98:	6125                	addi	sp,sp,96
     b9a:	8082                	ret

0000000000000b9c <stat>:

int
stat(const char *n, struct stat *st)
{
     b9c:	1101                	addi	sp,sp,-32
     b9e:	ec06                	sd	ra,24(sp)
     ba0:	e822                	sd	s0,16(sp)
     ba2:	e04a                	sd	s2,0(sp)
     ba4:	1000                	addi	s0,sp,32
     ba6:	892e                	mv	s2,a1
  int fd;
  int r;

  fd = open(n, O_RDONLY);
     ba8:	4581                	li	a1,0
     baa:	198000ef          	jal	d42 <open>
  if (fd < 0)
     bae:	02054263          	bltz	a0,bd2 <stat+0x36>
     bb2:	e426                	sd	s1,8(sp)
     bb4:	84aa                	mv	s1,a0
    return -1;
  r = fstat(fd, st);
     bb6:	85ca                	mv	a1,s2
     bb8:	1a2000ef          	jal	d5a <fstat>
     bbc:	892a                	mv	s2,a0
  close(fd);
     bbe:	8526                	mv	a0,s1
     bc0:	16a000ef          	jal	d2a <close>
  return r;
     bc4:	64a2                	ld	s1,8(sp)
}
     bc6:	854a                	mv	a0,s2
     bc8:	60e2                	ld	ra,24(sp)
     bca:	6442                	ld	s0,16(sp)
     bcc:	6902                	ld	s2,0(sp)
     bce:	6105                	addi	sp,sp,32
     bd0:	8082                	ret
    return -1;
     bd2:	57fd                	li	a5,-1
     bd4:	893e                	mv	s2,a5
     bd6:	bfc5                	j	bc6 <stat+0x2a>

0000000000000bd8 <atoi>:

int
atoi(const char *s)
{
     bd8:	1141                	addi	sp,sp,-16
     bda:	e406                	sd	ra,8(sp)
     bdc:	e022                	sd	s0,0(sp)
     bde:	0800                	addi	s0,sp,16
  int n;

  n = 0;
  while ('0' <= *s && *s <= '9')
     be0:	00054683          	lbu	a3,0(a0)
     be4:	fd06879b          	addiw	a5,a3,-48
     be8:	0ff7f793          	zext.b	a5,a5
     bec:	4625                	li	a2,9
     bee:	02f66963          	bltu	a2,a5,c20 <atoi+0x48>
     bf2:	872a                	mv	a4,a0
  n = 0;
     bf4:	4501                	li	a0,0
    n = n * 10 + *s++ - '0';
     bf6:	0705                	addi	a4,a4,1
     bf8:	0025179b          	slliw	a5,a0,0x2
     bfc:	9fa9                	addw	a5,a5,a0
     bfe:	0017979b          	slliw	a5,a5,0x1
     c02:	9fb5                	addw	a5,a5,a3
     c04:	fd07851b          	addiw	a0,a5,-48
  while ('0' <= *s && *s <= '9')
     c08:	00074683          	lbu	a3,0(a4)
     c0c:	fd06879b          	addiw	a5,a3,-48
     c10:	0ff7f793          	zext.b	a5,a5
     c14:	fef671e3          	bgeu	a2,a5,bf6 <atoi+0x1e>
  return n;
}
     c18:	60a2                	ld	ra,8(sp)
     c1a:	6402                	ld	s0,0(sp)
     c1c:	0141                	addi	sp,sp,16
     c1e:	8082                	ret
  n = 0;
     c20:	4501                	li	a0,0
     c22:	bfdd                	j	c18 <atoi+0x40>

0000000000000c24 <memmove>:

void *
memmove(void *vdst, const void *vsrc, int n)
{
     c24:	1141                	addi	sp,sp,-16
     c26:	e406                	sd	ra,8(sp)
     c28:	e022                	sd	s0,0(sp)
     c2a:	0800                	addi	s0,sp,16
  char *dst;
  const char *src;

  dst = vdst;
  src = vsrc;
  if (src > dst) {
     c2c:	02b57563          	bgeu	a0,a1,c56 <memmove+0x32>
    while (n-- > 0)
     c30:	00c05f63          	blez	a2,c4e <memmove+0x2a>
     c34:	1602                	slli	a2,a2,0x20
     c36:	9201                	srli	a2,a2,0x20
     c38:	00c507b3          	add	a5,a0,a2
  dst = vdst;
     c3c:	872a                	mv	a4,a0
      *dst++ = *src++;
     c3e:	0585                	addi	a1,a1,1
     c40:	0705                	addi	a4,a4,1
     c42:	fff5c683          	lbu	a3,-1(a1)
     c46:	fed70fa3          	sb	a3,-1(a4)
    while (n-- > 0)
     c4a:	fee79ae3          	bne	a5,a4,c3e <memmove+0x1a>
    src += n;
    while (n-- > 0)
      *--dst = *--src;
  }
  return vdst;
}
     c4e:	60a2                	ld	ra,8(sp)
     c50:	6402                	ld	s0,0(sp)
     c52:	0141                	addi	sp,sp,16
     c54:	8082                	ret
    while (n-- > 0)
     c56:	fec05ce3          	blez	a2,c4e <memmove+0x2a>
    dst += n;
     c5a:	00c50733          	add	a4,a0,a2
    src += n;
     c5e:	95b2                	add	a1,a1,a2
     c60:	fff6079b          	addiw	a5,a2,-1
     c64:	1782                	slli	a5,a5,0x20
     c66:	9381                	srli	a5,a5,0x20
     c68:	fff7c793          	not	a5,a5
     c6c:	97ba                	add	a5,a5,a4
      *--dst = *--src;
     c6e:	15fd                	addi	a1,a1,-1
     c70:	177d                	addi	a4,a4,-1
     c72:	0005c683          	lbu	a3,0(a1)
     c76:	00d70023          	sb	a3,0(a4)
    while (n-- > 0)
     c7a:	fef71ae3          	bne	a4,a5,c6e <memmove+0x4a>
     c7e:	bfc1                	j	c4e <memmove+0x2a>

0000000000000c80 <memcmp>:

int
memcmp(const void *s1, const void *s2, uint n)
{
     c80:	1141                	addi	sp,sp,-16
     c82:	e406                	sd	ra,8(sp)
     c84:	e022                	sd	s0,0(sp)
     c86:	0800                	addi	s0,sp,16
  const char *p1 = s1, *p2 = s2;
  while (n-- > 0) {
     c88:	c61d                	beqz	a2,cb6 <memcmp+0x36>
     c8a:	1602                	slli	a2,a2,0x20
     c8c:	9201                	srli	a2,a2,0x20
     c8e:	00c506b3          	add	a3,a0,a2
    if (*p1 != *p2) {
     c92:	00054783          	lbu	a5,0(a0)
     c96:	0005c703          	lbu	a4,0(a1)
     c9a:	00e79863          	bne	a5,a4,caa <memcmp+0x2a>
      return *p1 - *p2;
    }
    p1++;
     c9e:	0505                	addi	a0,a0,1
    p2++;
     ca0:	0585                	addi	a1,a1,1
  while (n-- > 0) {
     ca2:	fed518e3          	bne	a0,a3,c92 <memcmp+0x12>
  }
  return 0;
     ca6:	4501                	li	a0,0
     ca8:	a019                	j	cae <memcmp+0x2e>
      return *p1 - *p2;
     caa:	40e7853b          	subw	a0,a5,a4
}
     cae:	60a2                	ld	ra,8(sp)
     cb0:	6402                	ld	s0,0(sp)
     cb2:	0141                	addi	sp,sp,16
     cb4:	8082                	ret
  return 0;
     cb6:	4501                	li	a0,0
     cb8:	bfdd                	j	cae <memcmp+0x2e>

0000000000000cba <memcpy>:

void *
memcpy(void *dst, const void *src, uint n)
{
     cba:	1141                	addi	sp,sp,-16
     cbc:	e406                	sd	ra,8(sp)
     cbe:	e022                	sd	s0,0(sp)
     cc0:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
     cc2:	f63ff0ef          	jal	c24 <memmove>
}
     cc6:	60a2                	ld	ra,8(sp)
     cc8:	6402                	ld	s0,0(sp)
     cca:	0141                	addi	sp,sp,16
     ccc:	8082                	ret

0000000000000cce <sbrk>:

char *
sbrk(int n)
{
     cce:	1141                	addi	sp,sp,-16
     cd0:	e406                	sd	ra,8(sp)
     cd2:	e022                	sd	s0,0(sp)
     cd4:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_EAGER);
     cd6:	4585                	li	a1,1
     cd8:	0b2000ef          	jal	d8a <sys_sbrk>
}
     cdc:	60a2                	ld	ra,8(sp)
     cde:	6402                	ld	s0,0(sp)
     ce0:	0141                	addi	sp,sp,16
     ce2:	8082                	ret

0000000000000ce4 <sbrklazy>:

char *
sbrklazy(int n)
{
     ce4:	1141                	addi	sp,sp,-16
     ce6:	e406                	sd	ra,8(sp)
     ce8:	e022                	sd	s0,0(sp)
     cea:	0800                	addi	s0,sp,16
  return sys_sbrk(n, SBRK_LAZY);
     cec:	4589                	li	a1,2
     cee:	09c000ef          	jal	d8a <sys_sbrk>
}
     cf2:	60a2                	ld	ra,8(sp)
     cf4:	6402                	ld	s0,0(sp)
     cf6:	0141                	addi	sp,sp,16
     cf8:	8082                	ret

0000000000000cfa <fork>:
# generated by usys.pl - do not edit
#include "kernel/syscall.h"
.global fork
fork:
 li a7, SYS_fork
     cfa:	4885                	li	a7,1
 ecall
     cfc:	00000073          	ecall
 ret
     d00:	8082                	ret

0000000000000d02 <exit>:
.global exit
exit:
 li a7, SYS_exit
     d02:	4889                	li	a7,2
 ecall
     d04:	00000073          	ecall
 ret
     d08:	8082                	ret

0000000000000d0a <wait>:
.global wait
wait:
 li a7, SYS_wait
     d0a:	488d                	li	a7,3
 ecall
     d0c:	00000073          	ecall
 ret
     d10:	8082                	ret

0000000000000d12 <pipe>:
.global pipe
pipe:
 li a7, SYS_pipe
     d12:	4891                	li	a7,4
 ecall
     d14:	00000073          	ecall
 ret
     d18:	8082                	ret

0000000000000d1a <read>:
.global read
read:
 li a7, SYS_read
     d1a:	4895                	li	a7,5
 ecall
     d1c:	00000073          	ecall
 ret
     d20:	8082                	ret

0000000000000d22 <write>:
.global write
write:
 li a7, SYS_write
     d22:	48c1                	li	a7,16
 ecall
     d24:	00000073          	ecall
 ret
     d28:	8082                	ret

0000000000000d2a <close>:
.global close
close:
 li a7, SYS_close
     d2a:	48d5                	li	a7,21
 ecall
     d2c:	00000073          	ecall
 ret
     d30:	8082                	ret

0000000000000d32 <kill>:
.global kill
kill:
 li a7, SYS_kill
     d32:	4899                	li	a7,6
 ecall
     d34:	00000073          	ecall
 ret
     d38:	8082                	ret

0000000000000d3a <exec>:
.global exec
exec:
 li a7, SYS_exec
     d3a:	489d                	li	a7,7
 ecall
     d3c:	00000073          	ecall
 ret
     d40:	8082                	ret

0000000000000d42 <open>:
.global open
open:
 li a7, SYS_open
     d42:	48bd                	li	a7,15
 ecall
     d44:	00000073          	ecall
 ret
     d48:	8082                	ret

0000000000000d4a <mknod>:
.global mknod
mknod:
 li a7, SYS_mknod
     d4a:	48c5                	li	a7,17
 ecall
     d4c:	00000073          	ecall
 ret
     d50:	8082                	ret

0000000000000d52 <unlink>:
.global unlink
unlink:
 li a7, SYS_unlink
     d52:	48c9                	li	a7,18
 ecall
     d54:	00000073          	ecall
 ret
     d58:	8082                	ret

0000000000000d5a <fstat>:
.global fstat
fstat:
 li a7, SYS_fstat
     d5a:	48a1                	li	a7,8
 ecall
     d5c:	00000073          	ecall
 ret
     d60:	8082                	ret

0000000000000d62 <link>:
.global link
link:
 li a7, SYS_link
     d62:	48cd                	li	a7,19
 ecall
     d64:	00000073          	ecall
 ret
     d68:	8082                	ret

0000000000000d6a <mkdir>:
.global mkdir
mkdir:
 li a7, SYS_mkdir
     d6a:	48d1                	li	a7,20
 ecall
     d6c:	00000073          	ecall
 ret
     d70:	8082                	ret

0000000000000d72 <chdir>:
.global chdir
chdir:
 li a7, SYS_chdir
     d72:	48a5                	li	a7,9
 ecall
     d74:	00000073          	ecall
 ret
     d78:	8082                	ret

0000000000000d7a <dup>:
.global dup
dup:
 li a7, SYS_dup
     d7a:	48a9                	li	a7,10
 ecall
     d7c:	00000073          	ecall
 ret
     d80:	8082                	ret

0000000000000d82 <getpid>:
.global getpid
getpid:
 li a7, SYS_getpid
     d82:	48ad                	li	a7,11
 ecall
     d84:	00000073          	ecall
 ret
     d88:	8082                	ret

0000000000000d8a <sys_sbrk>:
.global sys_sbrk
sys_sbrk:
 li a7, SYS_sbrk
     d8a:	48b1                	li	a7,12
 ecall
     d8c:	00000073          	ecall
 ret
     d90:	8082                	ret

0000000000000d92 <pause>:
.global pause
pause:
 li a7, SYS_pause
     d92:	48b5                	li	a7,13
 ecall
     d94:	00000073          	ecall
 ret
     d98:	8082                	ret

0000000000000d9a <uptime>:
.global uptime
uptime:
 li a7, SYS_uptime
     d9a:	48b9                	li	a7,14
 ecall
     d9c:	00000073          	ecall
 ret
     da0:	8082                	ret

0000000000000da2 <sync>:
.global sync
sync:
 li a7, SYS_sync
     da2:	48d9                	li	a7,22
 ecall
     da4:	00000073          	ecall
 ret
     da8:	8082                	ret

0000000000000daa <pause_proc>:
.global pause_proc
pause_proc:
 li a7, SYS_pause_proc
     daa:	48dd                	li	a7,23
 ecall
     dac:	00000073          	ecall
 ret
     db0:	8082                	ret

0000000000000db2 <resume_proc>:
.global resume_proc
resume_proc:
 li a7, SYS_resume_proc
     db2:	48e1                	li	a7,24
 ecall
     db4:	00000073          	ecall
 ret
     db8:	8082                	ret

0000000000000dba <shmget>:
.global shmget
shmget:
 li a7, SYS_shmget
     dba:	48e5                	li	a7,25
 ecall
     dbc:	00000073          	ecall
 ret
     dc0:	8082                	ret

0000000000000dc2 <shmat>:
.global shmat
shmat:
 li a7, SYS_shmat
     dc2:	48e9                	li	a7,26
 ecall
     dc4:	00000073          	ecall
 ret
     dc8:	8082                	ret

0000000000000dca <shmdt>:
.global shmdt
shmdt:
 li a7, SYS_shmdt
     dca:	48ed                	li	a7,27
 ecall
     dcc:	00000073          	ecall
 ret
     dd0:	8082                	ret

0000000000000dd2 <fdinfo>:
.global fdinfo
fdinfo:
 li a7, SYS_fdinfo
     dd2:	48f1                	li	a7,28
 ecall
     dd4:	00000073          	ecall
 ret
     dd8:	8082                	ret

0000000000000dda <klog>:
.global klog
klog:
 li a7, SYS_klog
     dda:	48f5                	li	a7,29
 ecall
     ddc:	00000073          	ecall
 ret
     de0:	8082                	ret

0000000000000de2 <setuid>:
.global setuid
setuid:
 li a7, SYS_setuid
     de2:	48f9                	li	a7,30
 ecall
     de4:	00000073          	ecall
 ret
     de8:	8082                	ret

0000000000000dea <getuid>:
.global getuid
getuid:
 li a7, SYS_getuid
     dea:	48fd                	li	a7,31
 ecall
     dec:	00000073          	ecall
 ret
     df0:	8082                	ret

0000000000000df2 <chmod>:
.global chmod
chmod:
 li a7, SYS_chmod
     df2:	02000893          	li	a7,32
 ecall
     df6:	00000073          	ecall
 ret
     dfa:	8082                	ret

0000000000000dfc <gettime>:
.global gettime
gettime:
 li a7, SYS_gettime
     dfc:	02100893          	li	a7,33
 ecall
     e00:	00000073          	ecall
 ret
     e04:	8082                	ret

0000000000000e06 <diskstat>:
.global diskstat
diskstat:
 li a7, SYS_diskstat
     e06:	02200893          	li	a7,34
 ecall
     e0a:	00000073          	ecall
 ret
     e0e:	8082                	ret

0000000000000e10 <lockstat>:
.global lockstat
lockstat:
 li a7, SYS_lockstat
     e10:	02300893          	li	a7,35
 ecall
     e14:	00000073          	ecall
 ret
     e18:	8082                	ret

0000000000000e1a <csrdump>:
.global csrdump
csrdump:
 li a7, SYS_csrdump
     e1a:	02400893          	li	a7,36
 ecall
     e1e:	00000073          	ecall
 ret
     e22:	8082                	ret

0000000000000e24 <tlbstat>:
.global tlbstat
tlbstat:
 li a7, SYS_tlbstat
     e24:	02500893          	li	a7,37
 ecall
     e28:	00000073          	ecall
 ret
     e2c:	8082                	ret

0000000000000e2e <putc>:

static char digits[] = "0123456789ABCDEF";

static void
putc(int fd, char c)
{
     e2e:	1101                	addi	sp,sp,-32
     e30:	ec06                	sd	ra,24(sp)
     e32:	e822                	sd	s0,16(sp)
     e34:	1000                	addi	s0,sp,32
     e36:	feb407a3          	sb	a1,-17(s0)
  write(fd, &c, 1);
     e3a:	4605                	li	a2,1
     e3c:	fef40593          	addi	a1,s0,-17
     e40:	ee3ff0ef          	jal	d22 <write>
}
     e44:	60e2                	ld	ra,24(sp)
     e46:	6442                	ld	s0,16(sp)
     e48:	6105                	addi	sp,sp,32
     e4a:	8082                	ret

0000000000000e4c <printint>:

static void
printint(int fd, long long xx, int base, int sgn)
{
     e4c:	715d                	addi	sp,sp,-80
     e4e:	e486                	sd	ra,72(sp)
     e50:	e0a2                	sd	s0,64(sp)
     e52:	f84a                	sd	s2,48(sp)
     e54:	f44e                	sd	s3,40(sp)
     e56:	0880                	addi	s0,sp,80
     e58:	892a                	mv	s2,a0
  char buf[20];
  int i, neg;
  unsigned long long x;

  neg = 0;
  if (sgn && xx < 0) {
     e5a:	c6d1                	beqz	a3,ee6 <printint+0x9a>
     e5c:	0805d563          	bgez	a1,ee6 <printint+0x9a>
    neg = 1;
    x = -xx;
     e60:	40b005b3          	neg	a1,a1
    neg = 1;
     e64:	4305                	li	t1,1
  } else {
    x = xx;
  }

  i = 0;
     e66:	fb840993          	addi	s3,s0,-72
  neg = 0;
     e6a:	86ce                	mv	a3,s3
  i = 0;
     e6c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
     e6e:	00001817          	auipc	a6,0x1
     e72:	f3280813          	addi	a6,a6,-206 # 1da0 <digits>
     e76:	88ba                	mv	a7,a4
     e78:	0017051b          	addiw	a0,a4,1
     e7c:	872a                	mv	a4,a0
     e7e:	02c5f7b3          	remu	a5,a1,a2
     e82:	97c2                	add	a5,a5,a6
     e84:	0007c783          	lbu	a5,0(a5)
     e88:	00f68023          	sb	a5,0(a3)
  } while ((x /= base) != 0);
     e8c:	87ae                	mv	a5,a1
     e8e:	02c5d5b3          	divu	a1,a1,a2
     e92:	0685                	addi	a3,a3,1
     e94:	fec7f1e3          	bgeu	a5,a2,e76 <printint+0x2a>
  if (neg)
     e98:	00030c63          	beqz	t1,eb0 <printint+0x64>
    buf[i++] = '-';
     e9c:	fd050793          	addi	a5,a0,-48
     ea0:	00878533          	add	a0,a5,s0
     ea4:	02d00793          	li	a5,45
     ea8:	fef50423          	sb	a5,-24(a0)
     eac:	0028871b          	addiw	a4,a7,2

  while (--i >= 0)
     eb0:	02e05563          	blez	a4,eda <printint+0x8e>
     eb4:	fc26                	sd	s1,56(sp)
     eb6:	377d                	addiw	a4,a4,-1
     eb8:	00e984b3          	add	s1,s3,a4
     ebc:	19fd                	addi	s3,s3,-1
     ebe:	99ba                	add	s3,s3,a4
     ec0:	1702                	slli	a4,a4,0x20
     ec2:	9301                	srli	a4,a4,0x20
     ec4:	40e989b3          	sub	s3,s3,a4
    putc(fd, buf[i]);
     ec8:	0004c583          	lbu	a1,0(s1)
     ecc:	854a                	mv	a0,s2
     ece:	f61ff0ef          	jal	e2e <putc>
  while (--i >= 0)
     ed2:	14fd                	addi	s1,s1,-1
     ed4:	ff349ae3          	bne	s1,s3,ec8 <printint+0x7c>
     ed8:	74e2                	ld	s1,56(sp)
}
     eda:	60a6                	ld	ra,72(sp)
     edc:	6406                	ld	s0,64(sp)
     ede:	7942                	ld	s2,48(sp)
     ee0:	79a2                	ld	s3,40(sp)
     ee2:	6161                	addi	sp,sp,80
     ee4:	8082                	ret
  neg = 0;
     ee6:	4301                	li	t1,0
     ee8:	bfbd                	j	e66 <printint+0x1a>

0000000000000eea <vprintf>:
}

// Print to the given fd. Only understands %d, %x, %p, %c, %s.
void
vprintf(int fd, const char *fmt, va_list ap)
{
     eea:	711d                	addi	sp,sp,-96
     eec:	ec86                	sd	ra,88(sp)
     eee:	e8a2                	sd	s0,80(sp)
     ef0:	e4a6                	sd	s1,72(sp)
     ef2:	1080                	addi	s0,sp,96
  char *s;
  int c0, c1, c2, i, state;

  state = 0;
  for (i = 0; fmt[i]; i++) {
     ef4:	0005c483          	lbu	s1,0(a1)
     ef8:	22048363          	beqz	s1,111e <vprintf+0x234>
     efc:	e0ca                	sd	s2,64(sp)
     efe:	fc4e                	sd	s3,56(sp)
     f00:	f852                	sd	s4,48(sp)
     f02:	f456                	sd	s5,40(sp)
     f04:	f05a                	sd	s6,32(sp)
     f06:	ec5e                	sd	s7,24(sp)
     f08:	e862                	sd	s8,16(sp)
     f0a:	8b2a                	mv	s6,a0
     f0c:	8a2e                	mv	s4,a1
     f0e:	8bb2                	mv	s7,a2
  state = 0;
     f10:	4981                	li	s3,0
  for (i = 0; fmt[i]; i++) {
     f12:	4901                	li	s2,0
     f14:	4701                	li	a4,0
      if (c0 == '%') {
        state = '%';
      } else {
        putc(fd, c0);
      }
    } else if (state == '%') {
     f16:	02500a93          	li	s5,37
      c1 = c2 = 0;
      if (c0)
        c1 = fmt[i + 1] & 0xff;
      if (c1)
        c2 = fmt[i + 2] & 0xff;
      if (c0 == 'd') {
     f1a:	06400c13          	li	s8,100
     f1e:	a00d                	j	f40 <vprintf+0x56>
        putc(fd, c0);
     f20:	85a6                	mv	a1,s1
     f22:	855a                	mv	a0,s6
     f24:	f0bff0ef          	jal	e2e <putc>
     f28:	a019                	j	f2e <vprintf+0x44>
    } else if (state == '%') {
     f2a:	03598363          	beq	s3,s5,f50 <vprintf+0x66>
  for (i = 0; fmt[i]; i++) {
     f2e:	0019079b          	addiw	a5,s2,1
     f32:	893e                	mv	s2,a5
     f34:	873e                	mv	a4,a5
     f36:	97d2                	add	a5,a5,s4
     f38:	0007c483          	lbu	s1,0(a5)
     f3c:	1c048a63          	beqz	s1,1110 <vprintf+0x226>
    c0 = fmt[i] & 0xff;
     f40:	0004879b          	sext.w	a5,s1
    if (state == 0) {
     f44:	fe0993e3          	bnez	s3,f2a <vprintf+0x40>
      if (c0 == '%') {
     f48:	fd579ce3          	bne	a5,s5,f20 <vprintf+0x36>
        state = '%';
     f4c:	89be                	mv	s3,a5
     f4e:	b7c5                	j	f2e <vprintf+0x44>
        c1 = fmt[i + 1] & 0xff;
     f50:	00ea06b3          	add	a3,s4,a4
     f54:	0016c603          	lbu	a2,1(a3)
      if (c1)
     f58:	1c060863          	beqz	a2,1128 <vprintf+0x23e>
      if (c0 == 'd') {
     f5c:	03878763          	beq	a5,s8,f8a <vprintf+0xa0>
        printint(fd, va_arg(ap, int), 10, 1);
      } else if (c0 == 'l' && c1 == 'd') {
     f60:	f9478693          	addi	a3,a5,-108
     f64:	0016b693          	seqz	a3,a3
     f68:	f9c60593          	addi	a1,a2,-100
     f6c:	e99d                	bnez	a1,fa2 <vprintf+0xb8>
     f6e:	ca95                	beqz	a3,fa2 <vprintf+0xb8>
        printint(fd, va_arg(ap, uint64), 10, 1);
     f70:	008b8493          	addi	s1,s7,8
     f74:	4685                	li	a3,1
     f76:	4629                	li	a2,10
     f78:	000bb583          	ld	a1,0(s7)
     f7c:	855a                	mv	a0,s6
     f7e:	ecfff0ef          	jal	e4c <printint>
        i += 1;
     f82:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 1);
     f84:	8ba6                	mv	s7,s1
        // Unknown % sequence.  Print it to draw attention.
        putc(fd, '%');
        putc(fd, c0);
      }

      state = 0;
     f86:	4981                	li	s3,0
     f88:	b75d                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, int), 10, 1);
     f8a:	008b8493          	addi	s1,s7,8
     f8e:	4685                	li	a3,1
     f90:	4629                	li	a2,10
     f92:	000ba583          	lw	a1,0(s7)
     f96:	855a                	mv	a0,s6
     f98:	eb5ff0ef          	jal	e4c <printint>
     f9c:	8ba6                	mv	s7,s1
      state = 0;
     f9e:	4981                	li	s3,0
     fa0:	b779                	j	f2e <vprintf+0x44>
        c2 = fmt[i + 2] & 0xff;
     fa2:	9752                	add	a4,a4,s4
     fa4:	00274583          	lbu	a1,2(a4)
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
     fa8:	f9460713          	addi	a4,a2,-108
     fac:	00173713          	seqz	a4,a4
     fb0:	8f75                	and	a4,a4,a3
     fb2:	f9c58513          	addi	a0,a1,-100
     fb6:	18051363          	bnez	a0,113c <vprintf+0x252>
     fba:	18070163          	beqz	a4,113c <vprintf+0x252>
        printint(fd, va_arg(ap, uint64), 10, 1);
     fbe:	008b8493          	addi	s1,s7,8
     fc2:	4685                	li	a3,1
     fc4:	4629                	li	a2,10
     fc6:	000bb583          	ld	a1,0(s7)
     fca:	855a                	mv	a0,s6
     fcc:	e81ff0ef          	jal	e4c <printint>
        i += 2;
     fd0:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 1);
     fd2:	8ba6                	mv	s7,s1
      state = 0;
     fd4:	4981                	li	s3,0
        i += 2;
     fd6:	bfa1                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 10, 0);
     fd8:	008b8493          	addi	s1,s7,8
     fdc:	4681                	li	a3,0
     fde:	4629                	li	a2,10
     fe0:	000be583          	lwu	a1,0(s7)
     fe4:	855a                	mv	a0,s6
     fe6:	e67ff0ef          	jal	e4c <printint>
     fea:	8ba6                	mv	s7,s1
      state = 0;
     fec:	4981                	li	s3,0
     fee:	b781                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
     ff0:	008b8493          	addi	s1,s7,8
     ff4:	4681                	li	a3,0
     ff6:	4629                	li	a2,10
     ff8:	000bb583          	ld	a1,0(s7)
     ffc:	855a                	mv	a0,s6
     ffe:	e4fff0ef          	jal	e4c <printint>
        i += 1;
    1002:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 10, 0);
    1004:	8ba6                	mv	s7,s1
      state = 0;
    1006:	4981                	li	s3,0
    1008:	b71d                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 10, 0);
    100a:	008b8493          	addi	s1,s7,8
    100e:	4681                	li	a3,0
    1010:	4629                	li	a2,10
    1012:	000bb583          	ld	a1,0(s7)
    1016:	855a                	mv	a0,s6
    1018:	e35ff0ef          	jal	e4c <printint>
        i += 2;
    101c:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 10, 0);
    101e:	8ba6                	mv	s7,s1
      state = 0;
    1020:	4981                	li	s3,0
        i += 2;
    1022:	b731                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint32), 16, 0);
    1024:	008b8493          	addi	s1,s7,8
    1028:	4681                	li	a3,0
    102a:	4641                	li	a2,16
    102c:	000be583          	lwu	a1,0(s7)
    1030:	855a                	mv	a0,s6
    1032:	e1bff0ef          	jal	e4c <printint>
    1036:	8ba6                	mv	s7,s1
      state = 0;
    1038:	4981                	li	s3,0
    103a:	bdd5                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    103c:	008b8493          	addi	s1,s7,8
    1040:	4681                	li	a3,0
    1042:	4641                	li	a2,16
    1044:	000bb583          	ld	a1,0(s7)
    1048:	855a                	mv	a0,s6
    104a:	e03ff0ef          	jal	e4c <printint>
        i += 1;
    104e:	2905                	addiw	s2,s2,1
        printint(fd, va_arg(ap, uint64), 16, 0);
    1050:	8ba6                	mv	s7,s1
      state = 0;
    1052:	4981                	li	s3,0
    1054:	bde9                	j	f2e <vprintf+0x44>
        printint(fd, va_arg(ap, uint64), 16, 0);
    1056:	008b8493          	addi	s1,s7,8
    105a:	4681                	li	a3,0
    105c:	4641                	li	a2,16
    105e:	000bb583          	ld	a1,0(s7)
    1062:	855a                	mv	a0,s6
    1064:	de9ff0ef          	jal	e4c <printint>
        i += 2;
    1068:	2909                	addiw	s2,s2,2
        printint(fd, va_arg(ap, uint64), 16, 0);
    106a:	8ba6                	mv	s7,s1
      state = 0;
    106c:	4981                	li	s3,0
        i += 2;
    106e:	b5c1                	j	f2e <vprintf+0x44>
    1070:	e466                	sd	s9,8(sp)
        printptr(fd, va_arg(ap, uint64));
    1072:	008b8793          	addi	a5,s7,8
    1076:	8cbe                	mv	s9,a5
    1078:	000bb983          	ld	s3,0(s7)
  putc(fd, '0');
    107c:	03000593          	li	a1,48
    1080:	855a                	mv	a0,s6
    1082:	dadff0ef          	jal	e2e <putc>
  putc(fd, 'x');
    1086:	07800593          	li	a1,120
    108a:	855a                	mv	a0,s6
    108c:	da3ff0ef          	jal	e2e <putc>
    1090:	44c1                	li	s1,16
    putc(fd, digits[x >> (sizeof(uint64) * 8 - 4)]);
    1092:	00001b97          	auipc	s7,0x1
    1096:	d0eb8b93          	addi	s7,s7,-754 # 1da0 <digits>
    109a:	03c9d793          	srli	a5,s3,0x3c
    109e:	97de                	add	a5,a5,s7
    10a0:	0007c583          	lbu	a1,0(a5)
    10a4:	855a                	mv	a0,s6
    10a6:	d89ff0ef          	jal	e2e <putc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    10aa:	0992                	slli	s3,s3,0x4
    10ac:	34fd                	addiw	s1,s1,-1
    10ae:	f4f5                	bnez	s1,109a <vprintf+0x1b0>
        printptr(fd, va_arg(ap, uint64));
    10b0:	8be6                	mv	s7,s9
      state = 0;
    10b2:	4981                	li	s3,0
    10b4:	6ca2                	ld	s9,8(sp)
    10b6:	bda5                	j	f2e <vprintf+0x44>
        putc(fd, va_arg(ap, uint32));
    10b8:	008b8493          	addi	s1,s7,8
    10bc:	000bc583          	lbu	a1,0(s7)
    10c0:	855a                	mv	a0,s6
    10c2:	d6dff0ef          	jal	e2e <putc>
    10c6:	8ba6                	mv	s7,s1
      state = 0;
    10c8:	4981                	li	s3,0
    10ca:	b595                	j	f2e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    10cc:	008b8993          	addi	s3,s7,8
    10d0:	000bb483          	ld	s1,0(s7)
    10d4:	cc91                	beqz	s1,10f0 <vprintf+0x206>
        for (; *s; s++)
    10d6:	0004c583          	lbu	a1,0(s1)
    10da:	c985                	beqz	a1,110a <vprintf+0x220>
          putc(fd, *s);
    10dc:	855a                	mv	a0,s6
    10de:	d51ff0ef          	jal	e2e <putc>
        for (; *s; s++)
    10e2:	0485                	addi	s1,s1,1
    10e4:	0004c583          	lbu	a1,0(s1)
    10e8:	f9f5                	bnez	a1,10dc <vprintf+0x1f2>
        if ((s = va_arg(ap, char *)) == 0)
    10ea:	8bce                	mv	s7,s3
      state = 0;
    10ec:	4981                	li	s3,0
    10ee:	b581                	j	f2e <vprintf+0x44>
          s = "(null)";
    10f0:	00001497          	auipc	s1,0x1
    10f4:	ca848493          	addi	s1,s1,-856 # 1d98 <malloc+0xb0c>
        for (; *s; s++)
    10f8:	02800593          	li	a1,40
    10fc:	b7c5                	j	10dc <vprintf+0x1f2>
        putc(fd, '%');
    10fe:	85be                	mv	a1,a5
    1100:	855a                	mv	a0,s6
    1102:	d2dff0ef          	jal	e2e <putc>
      state = 0;
    1106:	4981                	li	s3,0
    1108:	b51d                	j	f2e <vprintf+0x44>
        if ((s = va_arg(ap, char *)) == 0)
    110a:	8bce                	mv	s7,s3
      state = 0;
    110c:	4981                	li	s3,0
    110e:	b505                	j	f2e <vprintf+0x44>
    1110:	6906                	ld	s2,64(sp)
    1112:	79e2                	ld	s3,56(sp)
    1114:	7a42                	ld	s4,48(sp)
    1116:	7aa2                	ld	s5,40(sp)
    1118:	7b02                	ld	s6,32(sp)
    111a:	6be2                	ld	s7,24(sp)
    111c:	6c42                	ld	s8,16(sp)
    }
  }
}
    111e:	60e6                	ld	ra,88(sp)
    1120:	6446                	ld	s0,80(sp)
    1122:	64a6                	ld	s1,72(sp)
    1124:	6125                	addi	sp,sp,96
    1126:	8082                	ret
      if (c0 == 'd') {
    1128:	06400713          	li	a4,100
    112c:	e4e78fe3          	beq	a5,a4,f8a <vprintf+0xa0>
      } else if (c0 == 'l' && c1 == 'd') {
    1130:	f9478693          	addi	a3,a5,-108
    1134:	0016b693          	seqz	a3,a3
      c1 = c2 = 0;
    1138:	85b2                	mv	a1,a2
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'd') {
    113a:	4701                	li	a4,0
      } else if (c0 == 'u') {
    113c:	07500513          	li	a0,117
    1140:	e8a78ce3          	beq	a5,a0,fd8 <vprintf+0xee>
      } else if (c0 == 'l' && c1 == 'u') {
    1144:	f8b60513          	addi	a0,a2,-117
    1148:	e119                	bnez	a0,114e <vprintf+0x264>
    114a:	ea0693e3          	bnez	a3,ff0 <vprintf+0x106>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'u') {
    114e:	f8b58513          	addi	a0,a1,-117
    1152:	e119                	bnez	a0,1158 <vprintf+0x26e>
    1154:	ea071be3          	bnez	a4,100a <vprintf+0x120>
      } else if (c0 == 'x') {
    1158:	07800513          	li	a0,120
    115c:	eca784e3          	beq	a5,a0,1024 <vprintf+0x13a>
      } else if (c0 == 'l' && c1 == 'x') {
    1160:	f8860613          	addi	a2,a2,-120
    1164:	e219                	bnez	a2,116a <vprintf+0x280>
    1166:	ec069be3          	bnez	a3,103c <vprintf+0x152>
      } else if (c0 == 'l' && c1 == 'l' && c2 == 'x') {
    116a:	f8858593          	addi	a1,a1,-120
    116e:	e199                	bnez	a1,1174 <vprintf+0x28a>
    1170:	ee0713e3          	bnez	a4,1056 <vprintf+0x16c>
      } else if (c0 == 'p') {
    1174:	07000713          	li	a4,112
    1178:	eee78ce3          	beq	a5,a4,1070 <vprintf+0x186>
      } else if (c0 == 'c') {
    117c:	06300713          	li	a4,99
    1180:	f2e78ce3          	beq	a5,a4,10b8 <vprintf+0x1ce>
      } else if (c0 == 's') {
    1184:	07300713          	li	a4,115
    1188:	f4e782e3          	beq	a5,a4,10cc <vprintf+0x1e2>
      } else if (c0 == '%') {
    118c:	02500713          	li	a4,37
    1190:	f6e787e3          	beq	a5,a4,10fe <vprintf+0x214>
        putc(fd, '%');
    1194:	02500593          	li	a1,37
    1198:	855a                	mv	a0,s6
    119a:	c95ff0ef          	jal	e2e <putc>
        putc(fd, c0);
    119e:	85a6                	mv	a1,s1
    11a0:	855a                	mv	a0,s6
    11a2:	c8dff0ef          	jal	e2e <putc>
      state = 0;
    11a6:	4981                	li	s3,0
    11a8:	b359                	j	f2e <vprintf+0x44>

00000000000011aa <fprintf>:

void
fprintf(int fd, const char *fmt, ...)
{
    11aa:	715d                	addi	sp,sp,-80
    11ac:	ec06                	sd	ra,24(sp)
    11ae:	e822                	sd	s0,16(sp)
    11b0:	1000                	addi	s0,sp,32
    11b2:	e010                	sd	a2,0(s0)
    11b4:	e414                	sd	a3,8(s0)
    11b6:	e818                	sd	a4,16(s0)
    11b8:	ec1c                	sd	a5,24(s0)
    11ba:	03043023          	sd	a6,32(s0)
    11be:	03143423          	sd	a7,40(s0)
  va_list ap;

  va_start(ap, fmt);
    11c2:	8622                	mv	a2,s0
    11c4:	fe843423          	sd	s0,-24(s0)
  vprintf(fd, fmt, ap);
    11c8:	d23ff0ef          	jal	eea <vprintf>
}
    11cc:	60e2                	ld	ra,24(sp)
    11ce:	6442                	ld	s0,16(sp)
    11d0:	6161                	addi	sp,sp,80
    11d2:	8082                	ret

00000000000011d4 <printf>:

void
printf(const char *fmt, ...)
{
    11d4:	711d                	addi	sp,sp,-96
    11d6:	ec06                	sd	ra,24(sp)
    11d8:	e822                	sd	s0,16(sp)
    11da:	1000                	addi	s0,sp,32
    11dc:	e40c                	sd	a1,8(s0)
    11de:	e810                	sd	a2,16(s0)
    11e0:	ec14                	sd	a3,24(s0)
    11e2:	f018                	sd	a4,32(s0)
    11e4:	f41c                	sd	a5,40(s0)
    11e6:	03043823          	sd	a6,48(s0)
    11ea:	03143c23          	sd	a7,56(s0)
  va_list ap;

  va_start(ap, fmt);
    11ee:	00840613          	addi	a2,s0,8
    11f2:	fec43423          	sd	a2,-24(s0)
  vprintf(1, fmt, ap);
    11f6:	85aa                	mv	a1,a0
    11f8:	4505                	li	a0,1
    11fa:	cf1ff0ef          	jal	eea <vprintf>
}
    11fe:	60e2                	ld	ra,24(sp)
    1200:	6442                	ld	s0,16(sp)
    1202:	6125                	addi	sp,sp,96
    1204:	8082                	ret

0000000000001206 <free>:
static Header base;
static Header *freep;

void
free(void *ap)
{
    1206:	1141                	addi	sp,sp,-16
    1208:	e406                	sd	ra,8(sp)
    120a:	e022                	sd	s0,0(sp)
    120c:	0800                	addi	s0,sp,16
  Header *bp, *p;

  bp = (Header *)ap - 1;
    120e:	ff050693          	addi	a3,a0,-16
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1212:	00002797          	auipc	a5,0x2
    1216:	dee7b783          	ld	a5,-530(a5) # 3000 <freep>
    121a:	a039                	j	1228 <free+0x22>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    121c:	6398                	ld	a4,0(a5)
    121e:	00e7e463          	bltu	a5,a4,1226 <free+0x20>
    1222:	00e6ea63          	bltu	a3,a4,1236 <free+0x30>
{
    1226:	87ba                	mv	a5,a4
  for (p = freep; !(bp > p && bp < p->s.ptr); p = p->s.ptr)
    1228:	fed7fae3          	bgeu	a5,a3,121c <free+0x16>
    122c:	6398                	ld	a4,0(a5)
    122e:	00e6e463          	bltu	a3,a4,1236 <free+0x30>
    if (p >= p->s.ptr && (bp > p || bp < p->s.ptr))
    1232:	fee7eae3          	bltu	a5,a4,1226 <free+0x20>
      break;
  if (bp + bp->s.size == p->s.ptr) {
    1236:	ff852583          	lw	a1,-8(a0)
    123a:	6390                	ld	a2,0(a5)
    123c:	02059813          	slli	a6,a1,0x20
    1240:	01c85713          	srli	a4,a6,0x1c
    1244:	9736                	add	a4,a4,a3
    1246:	02e60563          	beq	a2,a4,1270 <free+0x6a>
    bp->s.size += p->s.ptr->s.size;
    bp->s.ptr = p->s.ptr->s.ptr;
    124a:	fec53823          	sd	a2,-16(a0)
  } else
    bp->s.ptr = p->s.ptr;
  if (p + p->s.size == bp) {
    124e:	4790                	lw	a2,8(a5)
    1250:	02061593          	slli	a1,a2,0x20
    1254:	01c5d713          	srli	a4,a1,0x1c
    1258:	973e                	add	a4,a4,a5
    125a:	02e68263          	beq	a3,a4,127e <free+0x78>
    p->s.size += bp->s.size;
    p->s.ptr = bp->s.ptr;
    125e:	e394                	sd	a3,0(a5)
  } else
    p->s.ptr = bp;
  freep = p;
    1260:	00002717          	auipc	a4,0x2
    1264:	daf73023          	sd	a5,-608(a4) # 3000 <freep>
}
    1268:	60a2                	ld	ra,8(sp)
    126a:	6402                	ld	s0,0(sp)
    126c:	0141                	addi	sp,sp,16
    126e:	8082                	ret
    bp->s.size += p->s.ptr->s.size;
    1270:	4618                	lw	a4,8(a2)
    1272:	9f2d                	addw	a4,a4,a1
    1274:	fee52c23          	sw	a4,-8(a0)
    bp->s.ptr = p->s.ptr->s.ptr;
    1278:	6398                	ld	a4,0(a5)
    127a:	6310                	ld	a2,0(a4)
    127c:	b7f9                	j	124a <free+0x44>
    p->s.size += bp->s.size;
    127e:	ff852703          	lw	a4,-8(a0)
    1282:	9f31                	addw	a4,a4,a2
    1284:	c798                	sw	a4,8(a5)
    p->s.ptr = bp->s.ptr;
    1286:	ff053683          	ld	a3,-16(a0)
    128a:	bfd1                	j	125e <free+0x58>

000000000000128c <malloc>:
  return freep;
}

void *
malloc(uint nbytes)
{
    128c:	7139                	addi	sp,sp,-64
    128e:	fc06                	sd	ra,56(sp)
    1290:	f822                	sd	s0,48(sp)
    1292:	f04a                	sd	s2,32(sp)
    1294:	ec4e                	sd	s3,24(sp)
    1296:	0080                	addi	s0,sp,64
  Header *p, *prevp;
  uint nunits;

  nunits = (nbytes + sizeof(Header) - 1) / sizeof(Header) + 1;
    1298:	02051993          	slli	s3,a0,0x20
    129c:	0209d993          	srli	s3,s3,0x20
    12a0:	09bd                	addi	s3,s3,15
    12a2:	0049d993          	srli	s3,s3,0x4
    12a6:	2985                	addiw	s3,s3,1
    12a8:	894e                	mv	s2,s3
  if ((prevp = freep) == 0) {
    12aa:	00002517          	auipc	a0,0x2
    12ae:	d5653503          	ld	a0,-682(a0) # 3000 <freep>
    12b2:	c905                	beqz	a0,12e2 <malloc+0x56>
    base.s.ptr = freep = prevp = &base;
    base.s.size = 0;
  }
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    12b4:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    12b6:	4798                	lw	a4,8(a5)
    12b8:	09377663          	bgeu	a4,s3,1344 <malloc+0xb8>
    12bc:	f426                	sd	s1,40(sp)
    12be:	e852                	sd	s4,16(sp)
    12c0:	e456                	sd	s5,8(sp)
    12c2:	e05a                	sd	s6,0(sp)
  if (nu < 4096)
    12c4:	8a4e                	mv	s4,s3
    12c6:	6705                	lui	a4,0x1
    12c8:	00e9f363          	bgeu	s3,a4,12ce <malloc+0x42>
    12cc:	6a05                	lui	s4,0x1
    12ce:	000a0b1b          	sext.w	s6,s4
  p = sbrk(nu * sizeof(Header));
    12d2:	004a1a1b          	slliw	s4,s4,0x4
        p->s.size = nunits;
      }
      freep = prevp;
      return (void *)(p + 1);
    }
    if (p == freep)
    12d6:	00002497          	auipc	s1,0x2
    12da:	d2a48493          	addi	s1,s1,-726 # 3000 <freep>
  if (p == SBRK_ERROR)
    12de:	5afd                	li	s5,-1
    12e0:	a83d                	j	131e <malloc+0x92>
    12e2:	f426                	sd	s1,40(sp)
    12e4:	e852                	sd	s4,16(sp)
    12e6:	e456                	sd	s5,8(sp)
    12e8:	e05a                	sd	s6,0(sp)
    base.s.ptr = freep = prevp = &base;
    12ea:	00002797          	auipc	a5,0x2
    12ee:	d2678793          	addi	a5,a5,-730 # 3010 <base>
    12f2:	00002717          	auipc	a4,0x2
    12f6:	d0f73723          	sd	a5,-754(a4) # 3000 <freep>
    12fa:	e39c                	sd	a5,0(a5)
    base.s.size = 0;
    12fc:	0007a423          	sw	zero,8(a5)
    if (p->s.size >= nunits) {
    1300:	b7d1                	j	12c4 <malloc+0x38>
        prevp->s.ptr = p->s.ptr;
    1302:	6398                	ld	a4,0(a5)
    1304:	e118                	sd	a4,0(a0)
    1306:	a899                	j	135c <malloc+0xd0>
  hp->s.size = nu;
    1308:	01652423          	sw	s6,8(a0)
  free((void *)(hp + 1));
    130c:	0541                	addi	a0,a0,16
    130e:	ef9ff0ef          	jal	1206 <free>
  return freep;
    1312:	6088                	ld	a0,0(s1)
      if ((p = morecore(nunits)) == 0)
    1314:	c125                	beqz	a0,1374 <malloc+0xe8>
  for (p = prevp->s.ptr;; prevp = p, p = p->s.ptr) {
    1316:	611c                	ld	a5,0(a0)
    if (p->s.size >= nunits) {
    1318:	4798                	lw	a4,8(a5)
    131a:	03277163          	bgeu	a4,s2,133c <malloc+0xb0>
    if (p == freep)
    131e:	6098                	ld	a4,0(s1)
    1320:	853e                	mv	a0,a5
    1322:	fef71ae3          	bne	a4,a5,1316 <malloc+0x8a>
  p = sbrk(nu * sizeof(Header));
    1326:	8552                	mv	a0,s4
    1328:	9a7ff0ef          	jal	cce <sbrk>
  if (p == SBRK_ERROR)
    132c:	fd551ee3          	bne	a0,s5,1308 <malloc+0x7c>
        return 0;
    1330:	4501                	li	a0,0
    1332:	74a2                	ld	s1,40(sp)
    1334:	6a42                	ld	s4,16(sp)
    1336:	6aa2                	ld	s5,8(sp)
    1338:	6b02                	ld	s6,0(sp)
    133a:	a03d                	j	1368 <malloc+0xdc>
    133c:	74a2                	ld	s1,40(sp)
    133e:	6a42                	ld	s4,16(sp)
    1340:	6aa2                	ld	s5,8(sp)
    1342:	6b02                	ld	s6,0(sp)
      if (p->s.size == nunits)
    1344:	fae90fe3          	beq	s2,a4,1302 <malloc+0x76>
        p->s.size -= nunits;
    1348:	4137073b          	subw	a4,a4,s3
    134c:	c798                	sw	a4,8(a5)
        p += p->s.size;
    134e:	02071693          	slli	a3,a4,0x20
    1352:	01c6d713          	srli	a4,a3,0x1c
    1356:	97ba                	add	a5,a5,a4
        p->s.size = nunits;
    1358:	0137a423          	sw	s3,8(a5)
      freep = prevp;
    135c:	00002717          	auipc	a4,0x2
    1360:	caa73223          	sd	a0,-860(a4) # 3000 <freep>
      return (void *)(p + 1);
    1364:	01078513          	addi	a0,a5,16
  }
}
    1368:	70e2                	ld	ra,56(sp)
    136a:	7442                	ld	s0,48(sp)
    136c:	7902                	ld	s2,32(sp)
    136e:	69e2                	ld	s3,24(sp)
    1370:	6121                	addi	sp,sp,64
    1372:	8082                	ret
    1374:	74a2                	ld	s1,40(sp)
    1376:	6a42                	ld	s4,16(sp)
    1378:	6aa2                	ld	s5,8(sp)
    137a:	6b02                	ld	s6,0(sp)
    137c:	b7f5                	j	1368 <malloc+0xdc>
