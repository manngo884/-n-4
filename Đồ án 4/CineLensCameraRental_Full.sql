
CREATE DATABASE CineLensCameraRental COLLATE Vietnamese_CI_AS;
GO


/* ======================== PHẦN 1: 01_schema.sql ======================== */

USE CineLensCameraRental;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* ============================================================================
   NHÓM 1: PHÂN QUYỀN, NGƯỜI DÙNG, CẤU HÌNH VÀ ĐIỀU KHOẢN (4 BẢNG)
   ============================================================================ */

-- Bảng 17: VaiTro (3 vai trò tĩnh RBAC)
CREATE TABLE dbo.VaiTro (
    MaVaiTro    INT IDENTITY(1,1) NOT NULL,
    TenVaiTro   VARCHAR(50)       NOT NULL,
    MoTa        NVARCHAR(255)     NULL,
    CONSTRAINT PK_VaiTro PRIMARY KEY CLUSTERED (MaVaiTro),
    CONSTRAINT UQ_VaiTro_TenVaiTro UNIQUE (TenVaiTro),
    CONSTRAINT CK_VaiTro_TenVaiTro CHECK (TenVaiTro IN ('KHACH_HANG', 'NHAN_VIEN', 'ADMIN'))
);
GO

-- Bảng 16: NguoiDung
CREATE TABLE dbo.NguoiDung (
    MaNguoiDung         INT IDENTITY(1,1) NOT NULL,
    HoTen               NVARCHAR(100)     NOT NULL,
    Email               VARCHAR(100)      NOT NULL,
    SoDienThoai         VARCHAR(20)       NOT NULL,
    MatKhauHash         VARCHAR(255)      NOT NULL,
    MaVaiTro            INT               NOT NULL,
    TrangThaiTaiKhoan   VARCHAR(20)       NOT NULL CONSTRAINT DF_NguoiDung_TrangThai DEFAULT 'ACTIVE',
    SoLanDangNhapSai    INT               NOT NULL CONSTRAINT DF_NguoiDung_SoLanSai DEFAULT 0,
    KhoaDenLuc          DATETIME2(0)      NULL,
    TokenVersion        INT               NOT NULL CONSTRAINT DF_NguoiDung_TokenVersion DEFAULT 1,
    ThoiGianTao         DATETIME2(0)      NOT NULL CONSTRAINT DF_NguoiDung_ThoiGianTao DEFAULT GETDATE(),
    ThoiGianCapNhat     DATETIME2(0)      NULL,
    CONSTRAINT PK_NguoiDung PRIMARY KEY CLUSTERED (MaNguoiDung),
    CONSTRAINT UQ_NguoiDung_Email UNIQUE (Email),
    CONSTRAINT UQ_NguoiDung_SoDienThoai UNIQUE (SoDienThoai),
    CONSTRAINT CK_NguoiDung_TrangThai CHECK (TrangThaiTaiKhoan IN ('ACTIVE', 'LOCKED', 'DISABLED')),
    CONSTRAINT CK_NguoiDung_SoLanSai CHECK (SoLanDangNhapSai >= 0),
    CONSTRAINT CK_NguoiDung_TokenVersion CHECK (TokenVersion >= 1)
);
GO

-- Bảng 25: CauHinhHeThong (Tham số vận hành BR-11)
CREATE TABLE dbo.CauHinhHeThong (
    MaCauHinh       INT IDENTITY(1,1) NOT NULL,
    TenCauHinh      VARCHAR(100)      NOT NULL,
    GiaTri          VARCHAR(255)      NOT NULL,
    DonVi           NVARCHAR(30)      NULL,
    MoTa            NVARCHAR(255)     NULL,
    ThoiGianCapNhat DATETIME2(0)      NOT NULL CONSTRAINT DF_CauHinh_ThoiGianCapNhat DEFAULT GETDATE(),
    CONSTRAINT PK_CauHinhHeThong PRIMARY KEY CLUSTERED (MaCauHinh),
    CONSTRAINT UQ_CauHinhHeThong_TenCauHinh UNIQUE (TenCauHinh)
);
GO

-- Bảng 12: DieuKhoanThue (Phiên bản điều khoản & cam kết thuê thiết bị BR-10)
CREATE TABLE dbo.DieuKhoanThue (
    MaDieuKhoan INT IDENTITY(1,1) NOT NULL,
    PhienBan    VARCHAR(20)       NOT NULL,
    TieuDe      NVARCHAR(200)     NOT NULL,
    NoiDung     NVARCHAR(MAX)     NOT NULL,
    NoiDungHash CHAR(64)          NOT NULL,
    TrangThai   VARCHAR(20)       NOT NULL CONSTRAINT DF_DieuKhoan_TrangThai DEFAULT 'ACTIVE',
    HieuLucTu   DATETIME2(0)      NOT NULL CONSTRAINT DF_DieuKhoan_HieuLucTu DEFAULT GETDATE(),
    CONSTRAINT PK_DieuKhoanThue PRIMARY KEY CLUSTERED (MaDieuKhoan),
    CONSTRAINT UQ_DieuKhoanThue_PhienBan UNIQUE (PhienBan),
    CONSTRAINT CK_DieuKhoanThue_TrangThai CHECK (TrangThai IN ('ACTIVE', 'ARCHIVED'))
);
GO

/* ============================================================================
   NHÓM 2: DANH MỤC, THƯƠNG HIỆU, SẢN PHẨM, THIẾT BỊ VẬT LÝ & BẢO TRÌ (6 BẢNG)
   ============================================================================ */

-- Bảng 29: DanhMuc
CREATE TABLE dbo.DanhMuc (
    MaDanhMuc   INT IDENTITY(1,1) NOT NULL,
    TenDanhMuc  NVARCHAR(100)     NOT NULL,
    MoTa        NVARCHAR(255)     NULL,
    TrangThai   VARCHAR(20)       NOT NULL CONSTRAINT DF_DanhMuc_TrangThai DEFAULT 'ACTIVE',
    ThoiGianTao DATETIME2(0)      NOT NULL CONSTRAINT DF_DanhMuc_ThoiGianTao DEFAULT GETDATE(),
    CONSTRAINT PK_DanhMuc PRIMARY KEY CLUSTERED (MaDanhMuc),
    CONSTRAINT UQ_DanhMuc_TenDanhMuc UNIQUE (TenDanhMuc),
    CONSTRAINT CK_DanhMuc_TrangThai CHECK (TrangThai IN ('ACTIVE', 'INACTIVE'))
);
GO

-- Bảng 26: ThuongHieu
CREATE TABLE dbo.ThuongHieu (
    MaThuongHieu    INT IDENTITY(1,1) NOT NULL,
    TenThuongHieu   NVARCHAR(100)     NOT NULL,
    QuocGia         NVARCHAR(100)     NULL,
    MoTa            NVARCHAR(255)     NULL,
    TrangThai       VARCHAR(20)       NOT NULL CONSTRAINT DF_ThuongHieu_TrangThai DEFAULT 'ACTIVE',
    CONSTRAINT PK_ThuongHieu PRIMARY KEY CLUSTERED (MaThuongHieu),
    CONSTRAINT UQ_ThuongHieu_TenThuongHieu UNIQUE (TenThuongHieu),
    CONSTRAINT CK_ThuongHieu_TrangThai CHECK (TrangThai IN ('ACTIVE', 'INACTIVE'))
);
GO

-- Bảng 18: SanPham
CREATE TABLE dbo.SanPham (
    MaSanPham           INT IDENTITY(1,1) NOT NULL,
    TenSanPham          NVARCHAR(200)     NOT NULL,
    MaDanhMuc           INT               NOT NULL,
    MaThuongHieu        INT               NOT NULL,
    MoTa                NVARCHAR(MAX)     NULL,
    ThongSoKyThuat      NVARCHAR(MAX)     NULL,
    PhuKienTieuChuan    NVARCHAR(MAX)     NULL,
    GiaThueNgay         DECIMAL(18,2)     NOT NULL,
    GiaTriThietBi       DECIMAL(18,2)     NULL,
    TrangThaiSanPham    VARCHAR(20)       NOT NULL CONSTRAINT DF_SanPham_TrangThai DEFAULT 'ACTIVE',
    ThoiGianTao         DATETIME2(0)      NOT NULL CONSTRAINT DF_SanPham_ThoiGianTao DEFAULT GETDATE(),
    CONSTRAINT PK_SanPham PRIMARY KEY CLUSTERED (MaSanPham),
    CONSTRAINT CK_SanPham_GiaThueNgay CHECK (GiaThueNgay > 0),
    CONSTRAINT CK_SanPham_GiaTriThietBi CHECK (GiaTriThietBi IS NULL OR GiaTriThietBi >= 0),
    CONSTRAINT CK_SanPham_TrangThai CHECK (TrangThaiSanPham IN ('ACTIVE', 'INACTIVE', 'DISCONTINUED'))
);
GO

-- Bảng 31: HinhAnhSanPham
CREATE TABLE dbo.HinhAnhSanPham (
    MaHinhAnh       INT IDENTITY(1,1) NOT NULL,
    MaSanPham       INT               NOT NULL,
    DuongDanAnh     NVARCHAR(MAX)     NOT NULL,
    LaAnhChinh      BIT               NOT NULL CONSTRAINT DF_HinhAnhSanPham_LaAnhChinh DEFAULT 0,
    ThuTuHienThi    INT               NOT NULL CONSTRAINT DF_HinhAnhSanPham_ThuTu DEFAULT 1,
    CONSTRAINT PK_HinhAnhSanPham PRIMARY KEY CLUSTERED (MaHinhAnh),
    CONSTRAINT CK_HinhAnhSanPham_ThuTu CHECK (ThuTuHienThi >= 1)
);
GO

-- Bảng 19: ThietBiVatLy
CREATE TABLE dbo.ThietBiVatLy (
    MaThietBi           INT IDENTITY(1,1) NOT NULL,
    MaSanPham           INT               NOT NULL,
    SoSerial            VARCHAR(100)      NOT NULL,
    TrangThaiVatLy      VARCHAR(20)       NOT NULL CONSTRAINT DF_ThietBiVatLy_TrangThai DEFAULT 'AVAILABLE',
    TinhTrangNgoaiHinh  NVARCHAR(255)     NULL,
    ThoiGianNhap        DATETIME2(0)      NOT NULL CONSTRAINT DF_ThietBiVatLy_ThoiGianNhap DEFAULT GETDATE(),
    DaXoaMem            BIT               NOT NULL CONSTRAINT DF_ThietBiVatLy_DaXoaMem DEFAULT 0,
    CONSTRAINT PK_ThietBiVatLy PRIMARY KEY CLUSTERED (MaThietBi),
    CONSTRAINT UQ_ThietBiVatLy_SoSerial UNIQUE (SoSerial),
    CONSTRAINT UQ_ThietBiVatLy_MaThietBi_MaSanPham UNIQUE (MaThietBi, MaSanPham),
    CONSTRAINT CK_ThietBiVatLy_TrangThai CHECK (TrangThaiVatLy IN ('AVAILABLE', 'MAINTENANCE', 'BROKEN'))
);
GO

-- Bảng 22: LichSuBaoTri
CREATE TABLE dbo.LichSuBaoTri (
    MaBaoTri        INT IDENTITY(1,1) NOT NULL,
    MaThietBi       INT               NOT NULL,
    LyDoBaoTri      NVARCHAR(500)     NOT NULL,
    NgayBatDau      DATETIME2(0)      NOT NULL CONSTRAINT DF_LichSuBaoTri_NgayBatDau DEFAULT GETDATE(),
    NgayKetThuc     DATETIME2(0)      NULL,
    KetQuaSuaChua   NVARCHAR(500)     NULL,
    ChiPhiSuaChua   DECIMAL(18,2)     NULL,
    MaNguoiThucHien INT               NOT NULL,
    CONSTRAINT PK_LichSuBaoTri PRIMARY KEY CLUSTERED (MaBaoTri),
    CONSTRAINT CK_LichSuBaoTri_ChiPhi CHECK (ChiPhiSuaChua IS NULL OR ChiPhiSuaChua >= 0),
    CONSTRAINT CK_LichSuBaoTri_Ngay CHECK (NgayKetThuc IS NULL OR NgayKetThuc >= NgayBatDau)
);
GO

/* ============================================================================
   NHÓM 3: GIỎ HÀNG VÀ YÊU THÍCH (3 BẢNG)
   ============================================================================ */

-- Bảng 27: GioHang
CREATE TABLE dbo.GioHang (
    MaGioHang       INT IDENTITY(1,1) NOT NULL,
    MaKhachHang     INT               NOT NULL,
    NgayNhanChung   DATE              NULL,
    NgayTraChung    DATE              NULL,
    ThoiGianCapNhat DATETIME2(0)      NOT NULL CONSTRAINT DF_GioHang_ThoiGianCapNhat DEFAULT GETDATE(),
    CONSTRAINT PK_GioHang PRIMARY KEY CLUSTERED (MaGioHang),
    CONSTRAINT UQ_GioHang_MaKhachHang UNIQUE (MaKhachHang),
    CONSTRAINT CK_GioHang_Ngay CHECK (NgayTraChung IS NULL OR NgayNhanChung IS NULL OR NgayTraChung >= NgayNhanChung)
);
GO

-- Bảng 28: ChiTietGioHang
CREATE TABLE dbo.ChiTietGioHang (
    MaChiTietGio    INT IDENTITY(1,1) NOT NULL,
    MaGioHang       INT               NOT NULL,
    MaSanPham       INT               NOT NULL,
    SoLuong         INT               NOT NULL,
    CONSTRAINT PK_ChiTietGioHang PRIMARY KEY CLUSTERED (MaChiTietGio),
    CONSTRAINT UQ_ChiTietGioHang_Gio_SanPham UNIQUE (MaGioHang, MaSanPham),
    CONSTRAINT CK_ChiTietGioHang_SoLuong CHECK (SoLuong >= 1)
);
GO

-- Bảng 30: YeuThich
CREATE TABLE dbo.YeuThich (
    MaYeuThich  INT IDENTITY(1,1) NOT NULL,
    MaKhachHang INT               NOT NULL,
    MaSanPham   INT               NOT NULL,
    ThoiGianLuu DATETIME2(0)      NOT NULL CONSTRAINT DF_YeuThich_ThoiGianLuu DEFAULT GETDATE(),
    CONSTRAINT PK_YeuThich PRIMARY KEY CLUSTERED (MaYeuThich),
    CONSTRAINT UQ_YeuThich_Khach_SanPham UNIQUE (MaKhachHang, MaSanPham)
);
GO

/* ============================================================================
   NHÓM 4: ĐƠN THUÊ, XÁC MINH CCCD, ĐIỀU KHOẢN & SỔ THANH TOÁN BẤT BIẾN (7 BẢNG)
   ============================================================================ */

-- Bảng 1: DonThue
CREATE TABLE dbo.DonThue (
    MaDon                   INT IDENTITY(1,1) NOT NULL,
    MaKhachHang             INT               NOT NULL,
    NgayNhan                DATE              NOT NULL,
    NgayTra                 DATE              NOT NULL,
    SoNgayThue              INT               NOT NULL,
    TongTienThue            DECIMAL(18,2)     NOT NULL,
    TrangThaiDon            VARCHAR(30)       NOT NULL,
    ThoiGianTao             DATETIME2(0)      NOT NULL CONSTRAINT DF_DonThue_ThoiGianTao DEFAULT GETDATE(),
    ThoiGianHetHanThanhToan DATETIME2(0)      NOT NULL,
    TyLeThanhToanApDung     DECIMAL(5,2)      NOT NULL CONSTRAINT DF_DonThue_TyLe DEFAULT 35.00,
    HeSoPhatTreApDung       DECIMAL(5,2)      NOT NULL CONSTRAINT DF_DonThue_HeSoPhat DEFAULT 1.50,
    GioHanTraMayApDung      VARCHAR(5)        NOT NULL CONSTRAINT DF_DonThue_GioHanTra DEFAULT '20:00',
    GioMoCuaApDung          VARCHAR(5)        NOT NULL CONSTRAINT DF_DonThue_GioMoCua DEFAULT '08:00',
    GioDongCuaApDung        VARCHAR(5)        NOT NULL CONSTRAINT DF_DonThue_GioDongCua DEFAULT '20:00',
    TrangThaiBanGiao        VARCHAR(20)       NOT NULL CONSTRAINT DF_DonThue_TrangThaiBanGiao DEFAULT 'NOT_STARTED',
    ThoiGianBatDauBanGiao   DATETIME2(0)      NULL,
    ThoiGianTiepNhanTra     DATETIME2(0)      NULL,
    GhiChuKhachHang         NVARCHAR(500)     NULL,
    GhiChuNoiBo             NVARCHAR(500)     NULL,
    CONSTRAINT PK_DonThue PRIMARY KEY CLUSTERED (MaDon),
    CONSTRAINT UQ_DonThue_MaDon_MaKhachHang UNIQUE (MaDon, MaKhachHang),
    CONSTRAINT CK_DonThue_Ngay CHECK (NgayTra >= NgayNhan),
    CONSTRAINT CK_DonThue_SoNgayThue CHECK (SoNgayThue >= 1),
    CONSTRAINT CK_DonThue_TongTienThue CHECK (TongTienThue >= 0),
    CONSTRAINT CK_DonThue_TrangThaiDon CHECK (
        TrangThaiDon IN (
            'PENDING_PAYMENT', 'PENDING', 'CONFIRMED', 'PREPARING',
            'READY_FOR_PICKUP', 'RENTED', 'INSPECTION', 'COMPLETED',
            'CANCELLED', 'OVERDUE', 'DAMAGE_REPORTED'
        )
    ),
    CONSTRAINT CK_DonThue_TrangThaiBanGiao CHECK (
        TrangThaiBanGiao IN ('NOT_STARTED', 'IN_PROGRESS', 'COMPLETED', 'FAILED')
    )
);
GO

-- Bảng 2: ChiTietDonThue
CREATE TABLE dbo.ChiTietDonThue (
    MaChiTietDon    INT IDENTITY(1,1) NOT NULL,
    MaDon           INT               NOT NULL,
    MaSanPham       INT               NOT NULL,
    SoLuong         INT               NOT NULL,
    DonGiaThue      DECIMAL(18,2)     NOT NULL,
    ThanhTien       DECIMAL(18,2)     NOT NULL,
    CONSTRAINT PK_ChiTietDonThue PRIMARY KEY CLUSTERED (MaChiTietDon),
    CONSTRAINT UQ_ChiTietDonThue_MaDon_MaSanPham UNIQUE (MaDon, MaSanPham),
    CONSTRAINT UQ_ChiTietDonThue_MaChiTietDon_MaSanPham UNIQUE (MaChiTietDon, MaSanPham),
    CONSTRAINT UQ_ChiTietDonThue_MaChiTietDon_MaDon_MaSanPham UNIQUE (MaChiTietDon, MaDon, MaSanPham),
    CONSTRAINT CK_ChiTietDonThue_SoLuong CHECK (SoLuong >= 1),
    CONSTRAINT CK_ChiTietDonThue_DonGiaThue CHECK (DonGiaThue >= 0),
    CONSTRAINT CK_ChiTietDonThue_ThanhTien CHECK (ThanhTien >= 0)
);
GO

-- Bảng 8: ChiTietDonThue_ThietBi (Lịch sử gán/đổi Serial & kiểm tra thiết bị)
CREATE TABLE dbo.ChiTietDonThue_ThietBi (
    MaLanGan            INT IDENTITY(1,1) NOT NULL,
    MaChiTietDon        INT               NOT NULL,
    MaThietBi           INT               NOT NULL,
    MaSanPham           INT               NOT NULL,
    TrangThaiGan        VARCHAR(20)       NOT NULL,
    NgayGan             DATETIME2(0)      NOT NULL CONSTRAINT DF_ChiTietDonThue_ThietBi_NgayGan DEFAULT GETDATE(),
    MaNhanVienGan       INT               NOT NULL,
    TinhTrangChuanBi    NVARCHAR(500)     NULL,
    ThoiGianNhanLai     DATETIME2(0)      NULL,
    KetQuaKiemTra       VARCHAR(30)       NULL,
    GhiChuKiemTra       NVARCHAR(MAX)     NULL,
    NhaGiuChoLuc        DATETIME2(0)      NULL,
    CONSTRAINT PK_ChiTietDonThue_ThietBi PRIMARY KEY CLUSTERED (MaLanGan),
    CONSTRAINT CK_ChiTietDonThue_ThietBi_TrangThaiGan CHECK (TrangThaiGan IN ('ASSIGNED', 'REPLACED')),
    CONSTRAINT CK_ChiTietDonThue_ThietBi_KetQuaKiemTra CHECK (KetQuaKiemTra IS NULL OR KetQuaKiemTra IN ('NORMAL', 'DAMAGED', 'LOST'))
);
GO

-- Bảng 11: TaiLieuTam (Quản lý TempDocToken tải ảnh CCCD tạm trước tạo đơn)
CREATE TABLE dbo.TaiLieuTam (
    MaToken     VARCHAR(100)  NOT NULL,
    MaNguoiDung INT           NOT NULL,
    DuongDanTam VARCHAR(255)  NOT NULL,
    HetHanLuc   DATETIME2(0)  NOT NULL,
    DaSuDung    BIT           NOT NULL CONSTRAINT DF_TaiLieuTam_DaSuDung DEFAULT 0,
    CONSTRAINT PK_TaiLieuTam PRIMARY KEY CLUSTERED (MaToken)
);
GO

-- Bảng 3: XacMinhKhachHang
CREATE TABLE dbo.XacMinhKhachHang (
    MaXacMinh           INT IDENTITY(1,1) NOT NULL,
    MaDon               INT               NOT NULL,
    MaKhachHang         INT               NOT NULL,
    AnhCCCD             VARCHAR(255)      NULL,
    TrangThaiTaiLen     VARCHAR(20)       NOT NULL,
    TrangThaiXacMinh    VARCHAR(30)       NOT NULL,
    ThoiGianTaiLen      DATETIME2(0)      NULL,
    ThoiGianXacMinh     DATETIME2(0)      NULL,
    ThoiGianXoaAnh      DATETIME2(0)      NULL,
    SoLanThuXoaAnh      INT               NOT NULL CONSTRAINT DF_XacMinh_SoLanThu DEFAULT 0,
    MaNhanVien          INT               NULL,
    GhiChu              NVARCHAR(500)     NULL,
    CONSTRAINT PK_XacMinhKhachHang PRIMARY KEY CLUSTERED (MaXacMinh),
    CONSTRAINT UQ_XacMinhKhachHang_MaDon UNIQUE (MaDon),
    CONSTRAINT UQ_XacMinhKhachHang_MaXacMinh_MaDon UNIQUE (MaXacMinh, MaDon),
    CONSTRAINT CK_XacMinh_TrangThaiTaiLen CHECK (TrangThaiTaiLen IN ('NOT_UPLOADED', 'UPLOADED', 'DELETED')),
    CONSTRAINT CK_XacMinh_TrangThaiXacMinh CHECK (TrangThaiXacMinh IN ('PENDING_VERIFICATION', 'VERIFIED', 'REJECTED')),
    CONSTRAINT CK_XacMinh_SoLanThu CHECK (SoLanThuXoaAnh >= 0)
);
GO

-- Bảng 13: XacNhanDieuKhoan
CREATE TABLE dbo.XacNhanDieuKhoan (
    MaXacNhanDieuKhoan  INT IDENTITY(1,1) NOT NULL,
    MaDon               INT               NOT NULL,
    MaKhachHang         INT               NOT NULL,
    MaDieuKhoan         INT               NOT NULL,
    NoiDungHash         CHAR(64)          NOT NULL,
    DaCuonDenCuoi       BIT               NOT NULL CONSTRAINT DF_XacNhanDieuKhoan_DaCuon DEFAULT 1,
    ThoiGianXacNhan     DATETIME2(0)      NOT NULL CONSTRAINT DF_XacNhanDieuKhoan_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_XacNhanDieuKhoan PRIMARY KEY CLUSTERED (MaXacNhanDieuKhoan),
    CONSTRAINT UQ_XacNhanDieuKhoan_MaDon UNIQUE (MaDon),
    CONSTRAINT UQ_XacNhanDieuKhoan_MaXacNhan_MaDon UNIQUE (MaXacNhanDieuKhoan, MaDon)
);
GO

-- Bảng 4: ThanhToan (Sổ giao dịch tài chính bất biến Append-Only)
CREATE TABLE dbo.ThanhToan (
    MaThanhToan         INT IDENTITY(1,1) NOT NULL,
    MaDon               INT               NOT NULL,
    MaThanhToanGoc      INT               NULL,
    LoaiThanhToan       VARCHAR(30)       NOT NULL,
    SoTien              DECIMAL(18,2)     NOT NULL,
    PhuongThuc          VARCHAR(50)       NOT NULL,
    TrangThai           VARCHAR(30)       NOT NULL,
    MaThamChieu         VARCHAR(50)       NOT NULL,
    KhoaChongLap        VARCHAR(100)      NOT NULL,
    ThoiGianTao         DATETIME2(0)      NOT NULL CONSTRAINT DF_ThanhToan_ThoiGianTao DEFAULT GETDATE(),
    ThoiGianThanhToan   DATETIME2(0)      NULL,
    MaNhanVien          INT               NULL,
    GhiChu              NVARCHAR(500)     NULL,
    CONSTRAINT PK_ThanhToan PRIMARY KEY CLUSTERED (MaThanhToan),
    CONSTRAINT UQ_ThanhToan_MaThamChieu UNIQUE (MaThamChieu),
    CONSTRAINT UQ_ThanhToan_KhoaChongLap UNIQUE (KhoaChongLap),
    CONSTRAINT UQ_ThanhToan_MaThanhToan_MaDon UNIQUE (MaThanhToan, MaDon),
    CONSTRAINT CK_ThanhToan_LoaiThanhToan CHECK (
        LoaiThanhToan IN ('ONLINE_35_PERCENT', 'IN_STORE_65_PERCENT', 'RENTAL_REFUND', 'LATE_FEE', 'COMPENSATION_FEE')
    ),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien > 0),
    CONSTRAINT CK_ThanhToan_PhuongThuc CHECK (PhuongThuc IN ('Online', 'ChuyenKhoan', 'TienMat')),
    CONSTRAINT CK_ThanhToan_TrangThai CHECK (TrangThai IN ('PENDING', 'PAID', 'FAILED')),
    CONSTRAINT CK_ThanhToan_LienKetGoc CHECK (
        (LoaiThanhToan = 'RENTAL_REFUND' AND MaThanhToanGoc IS NOT NULL)
        OR (LoaiThanhToan <> 'RENTAL_REFUND' AND MaThanhToanGoc IS NULL)
    )
);
GO

/* ============================================================================
   NHÓM 5: BÀN GIAO, TRẢ MÁY VÀ BÁO CÁO HƯ HỎNG / ĐỀN BÙ (6 BẢNG)
   ============================================================================ */

-- Bảng 5: BienBanBanGiao
CREATE TABLE dbo.BienBanBanGiao (
    MaBienBan               INT IDENTITY(1,1) NOT NULL,
    MaDon                   INT               NOT NULL,
    MaKhachHang             INT               NOT NULL,
    MaNhanVien              INT               NOT NULL,
    MaXacMinh               INT               NOT NULL,
    MaXacNhanDieuKhoan      INT               NOT NULL,
    TrangThaiBienBan        VARCHAR(20)       NOT NULL CONSTRAINT DF_BienBanBanGiao_TrangThai DEFAULT 'DRAFT',
    KhachHangXacNhan        BIT               NOT NULL CONSTRAINT DF_BienBanBanGiao_KhachXacNhan DEFAULT 0,
    ThoiGianKhachXacNhan    DATETIME2(0)      NULL,
    NhanVienXacNhan         BIT               NOT NULL CONSTRAINT DF_BienBanBanGiao_NhanVienXacNhan DEFAULT 0,
    ThoiGianNhanVienXacNhan DATETIME2(0)      NULL,
    ThoiGianBanGiao         DATETIME2(0)      NULL,
    GhiChu                  NVARCHAR(MAX)     NULL,
    CONSTRAINT PK_BienBanBanGiao PRIMARY KEY CLUSTERED (MaBienBan),
    CONSTRAINT UQ_BienBanBanGiao_MaDon UNIQUE (MaDon),
    CONSTRAINT UQ_BienBanBanGiao_MaBienBan_MaDon UNIQUE (MaBienBan, MaDon),
    CONSTRAINT CK_BienBanBanGiao_TrangThai CHECK (TrangThaiBienBan IN ('DRAFT', 'FINALIZED'))
);
GO

-- Bảng 6: ChiTietBienBanThietBi
CREATE TABLE dbo.ChiTietBienBanThietBi (
    MaChiTietBienBan    INT IDENTITY(1,1) NOT NULL,
    MaBienBan           INT               NOT NULL,
    MaChiTietDon        INT               NOT NULL,
    MaThietBi           INT               NOT NULL,
    MaDon               INT               NOT NULL,
    MaSanPham           INT               NOT NULL,
    TinhTrangThietBi    NVARCHAR(MAX)     NOT NULL,
    CONSTRAINT PK_ChiTietBienBanThietBi PRIMARY KEY CLUSTERED (MaChiTietBienBan),
    CONSTRAINT UQ_ChiTietBienBan_BienBan_ThietBi UNIQUE (MaBienBan, MaThietBi),
    CONSTRAINT UQ_ChiTietBienBan_Don_ThietBi UNIQUE (MaDon, MaThietBi),
    CONSTRAINT UQ_ChiTietBienBan_MaCTBB_MaBienBan UNIQUE (MaChiTietBienBan, MaBienBan),
    CONSTRAINT UQ_ChiTietBienBan_MaCTBB_MaDon UNIQUE (MaChiTietBienBan, MaDon)
);
GO

-- Bảng 7: ChiTietPhuKienBanGiao
CREATE TABLE dbo.ChiTietPhuKienBanGiao (
    MaPhuKienBanGiao    INT IDENTITY(1,1) NOT NULL,
    MaChiTietBienBan    INT               NOT NULL,
    TenPhuKien          NVARCHAR(100)     NOT NULL,
    SoLuong             INT               NOT NULL,
    TinhTrang           NVARCHAR(255)     NOT NULL,
    CONSTRAINT PK_ChiTietPhuKienBanGiao PRIMARY KEY CLUSTERED (MaPhuKienBanGiao),
    CONSTRAINT UQ_ChiTietPhuKienBanGiao_Composite UNIQUE (MaPhuKienBanGiao, MaChiTietBienBan),
    CONSTRAINT CK_ChiTietPhuKienBanGiao_SoLuong CHECK (SoLuong >= 1)
);
GO

-- Bảng 15: ChiTietPhuKienTra
CREATE TABLE dbo.ChiTietPhuKienTra (
    MaPhuKienTra        INT IDENTITY(1,1) NOT NULL,
    MaPhuKienBanGiao    INT               NOT NULL,
    MaChiTietBienBan    INT               NOT NULL,
    MaDon               INT               NOT NULL,
    TenPhuKien          NVARCHAR(100)     NOT NULL,
    SoLuongBanGiao      INT               NOT NULL,
    SoLuongBinhThuong   INT               NOT NULL,
    SoLuongHuHong       INT               NOT NULL,
    SoLuongMat          INT               NOT NULL,
    GhiChu              NVARCHAR(255)     NULL,
    CONSTRAINT PK_ChiTietPhuKienTra PRIMARY KEY CLUSTERED (MaPhuKienTra),
    CONSTRAINT UQ_ChiTietPhuKienTra_MaPhuKienBanGiao UNIQUE (MaPhuKienBanGiao),
    CONSTRAINT UQ_ChiTietPhuKienTra_MaPhuKienTra_MaDon UNIQUE (MaPhuKienTra, MaDon),
    CONSTRAINT CK_ChiTietPhuKienTra_SLBanGiao CHECK (SoLuongBanGiao >= 1),
    CONSTRAINT CK_ChiTietPhuKienTra_SLBinhThuong CHECK (SoLuongBinhThuong >= 0),
    CONSTRAINT CK_ChiTietPhuKienTra_SLHuHong CHECK (SoLuongHuHong >= 0),
    CONSTRAINT CK_ChiTietPhuKienTra_SLMat CHECK (SoLuongMat >= 0),
    CONSTRAINT CK_ChiTietPhuKienTra_CanBangSoLuong CHECK (
        SoLuongBinhThuong + SoLuongHuHong + SoLuongMat = SoLuongBanGiao
    )
);
GO

-- Bảng 9: BaoCaoHuHong
CREATE TABLE dbo.BaoCaoHuHong (
    MaBaoCao            INT IDENTITY(1,1) NOT NULL,
    MaDon               INT               NOT NULL,
    MaThietBi           INT               NULL,
    MaPhuKienTra        INT               NULL,
    LoaiSuCo            VARCHAR(30)       NOT NULL,
    MoTa                NVARCHAR(MAX)     NOT NULL,
    MucDoThietHai       VARCHAR(50)       NOT NULL,
    MucDenBuDeXuat      DECIMAL(18,2)     NOT NULL,
    ChiPhiDenBu         DECIMAL(18,2)     NULL,
    PhanHoiKhachHang    VARCHAR(20)       NULL,
    LyDoKhieuNai        NVARCHAR(500)     NULL,
    ThoiGianPhanHoi     DATETIME2(0)      NULL,
    TrangThaiBaoCao     VARCHAR(20)       NOT NULL,
    MaNhanVien          INT               NOT NULL,
    MaAdminDuyet        INT               NULL,
    ThoiGianTao         DATETIME2(0)      NOT NULL CONSTRAINT DF_BaoCaoHuHong_ThoiGianTao DEFAULT GETDATE(),
    ThoiGianDuyet       DATETIME2(0)      NULL,
    CONSTRAINT PK_BaoCaoHuHong PRIMARY KEY CLUSTERED (MaBaoCao),
    CONSTRAINT CK_BaoCaoHuHong_LoaiSuCo CHECK (
        LoaiSuCo IN ('TRAY_XUOC_NANG', 'VO_KINH_CAM_BIEN', 'LOI_CHUC_NANG', 'MAT_PHU_KIEN', 'MAT_THIET_BI')
    ),
    CONSTRAINT CK_BaoCaoHuHong_MucDoThietHai CHECK (
        MucDoThietHai IN ('NHE', 'TRUNG_BINH', 'NANG', 'KHONG_THE_PHUC_HOI')
    ),
    CONSTRAINT CK_BaoCaoHuHong_MucDenBuDeXuat CHECK (MucDenBuDeXuat >= 0),
    CONSTRAINT CK_BaoCaoHuHong_ChiPhiDenBu CHECK (ChiPhiDenBu IS NULL OR ChiPhiDenBu >= 0),
    CONSTRAINT CK_BaoCaoHuHong_PhanHoi CHECK (PhanHoiKhachHang IS NULL OR PhanHoiKhachHang IN ('AGREED', 'DISPUTED')),
    CONSTRAINT CK_BaoCaoHuHong_TrangThai CHECK (
        TrangThaiBaoCao IN ('DRAFT', 'APPROVED', 'DISPUTED', 'RESOLVED')
    ),
    CONSTRAINT CK_BaoCaoHuHong_DoiTuongSuCo CHECK (
        (LoaiSuCo = 'MAT_PHU_KIEN' AND MaPhuKienTra IS NOT NULL AND MaThietBi IS NULL)
        OR (LoaiSuCo IN ('TRAY_XUOC_NANG', 'VO_KINH_CAM_BIEN', 'LOI_CHUC_NANG', 'MAT_THIET_BI') AND MaThietBi IS NOT NULL AND MaPhuKienTra IS NULL)
    ),
    CONSTRAINT CK_BaoCaoHuHong_TrangThai_ChiPhi CHECK (
        (TrangThaiBaoCao IN ('DRAFT', 'DISPUTED') AND ChiPhiDenBu IS NULL)
        OR (TrangThaiBaoCao IN ('APPROVED', 'RESOLVED') AND ChiPhiDenBu IS NOT NULL)
    )
);
GO

-- Bảng 14: ChiTietAnhBaoCaoHuHong
CREATE TABLE dbo.ChiTietAnhBaoCaoHuHong (
    MaAnh           INT IDENTITY(1,1) NOT NULL,
    MaBaoCao        INT               NOT NULL,
    DuongDanAnh     VARCHAR(255)      NOT NULL,
    MoTaAnh         NVARCHAR(255)     NULL,
    ThoiGianTaiLen  DATETIME2(0)      NOT NULL CONSTRAINT DF_ChiTietAnhBaoCao_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_ChiTietAnhBaoCaoHuHong PRIMARY KEY CLUSTERED (MaAnh)
);
GO

/* ============================================================================
   NHÓM 6: ĐÁNH GIÁ, THÔNG BÁO, NHẬT KÝ TRẠNG THÁI, AUDIT LOG & GỢI Ý (7 BẢNG)
   ============================================================================ */

-- Bảng 32: DanhGia
CREATE TABLE dbo.DanhGia (
    MaDanhGia       INT IDENTITY(1,1) NOT NULL,
    MaDon           INT               NOT NULL,
    MaSanPham       INT               NOT NULL,
    MaKhachHang     INT               NOT NULL,
    SoSao           INT               NOT NULL,
    NoiDung         NVARCHAR(1000)    NOT NULL,
    TrangThaiDuyet  VARCHAR(20)       NOT NULL CONSTRAINT DF_DanhGia_TrangThai DEFAULT 'PENDING_APPROVAL',
    MaAdminDuyet    INT               NULL,
    ThoiGianTao     DATETIME2(0)      NOT NULL CONSTRAINT DF_DanhGia_ThoiGianTao DEFAULT GETDATE(),
    ThoiGianDuyet   DATETIME2(0)      NULL,
    CONSTRAINT PK_DanhGia PRIMARY KEY CLUSTERED (MaDanhGia),
    CONSTRAINT UQ_DanhGia_MaDon_MaSanPham UNIQUE (MaDon, MaSanPham),
    CONSTRAINT CK_DanhGia_SoSao CHECK (SoSao BETWEEN 1 AND 5),
    CONSTRAINT CK_DanhGia_TrangThai CHECK (
        TrangThaiDuyet IN ('PENDING_APPROVAL', 'APPROVED', 'HIDDEN', 'DELETED')
    )
);
GO

-- Bảng 10: ThongBao
CREATE TABLE dbo.ThongBao (
    MaThongBao  INT IDENTITY(1,1) NOT NULL,
    MaNguoiDung INT               NOT NULL,
    MaDon       INT               NULL,
    LoaiSuKien  VARCHAR(50)       NOT NULL,
    TieuDe      NVARCHAR(200)     NULL,
    NoiDung     NVARCHAR(500)     NOT NULL,
    DaDoc       BIT               NOT NULL CONSTRAINT DF_ThongBao_DaDoc DEFAULT 0,
    ThoiGianTao DATETIME2(0)      NOT NULL CONSTRAINT DF_ThongBao_ThoiGianTao DEFAULT GETDATE(),
    CONSTRAINT PK_ThongBao PRIMARY KEY CLUSTERED (MaThongBao)
);
GO

-- Bảng 20: LichSuTrangThaiDon
CREATE TABLE dbo.LichSuTrangThaiDon (
    MaLichSu            INT IDENTITY(1,1) NOT NULL,
    MaDon               INT               NOT NULL,
    TrangThaiCu         VARCHAR(30)       NULL,
    TrangThaiMoi        VARCHAR(30)       NOT NULL,
    MaNguoiThucHien     INT               NULL,
    VaiTroNguoiThucHien VARCHAR(50)       NOT NULL,
    LyDoChuyen          NVARCHAR(500)     NULL,
    ThoiGianChuyen      DATETIME2(0)      NOT NULL CONSTRAINT DF_LichSuTrangThaiDon_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_LichSuTrangThaiDon PRIMARY KEY CLUSTERED (MaLichSu),
    CONSTRAINT CK_LichSuTrangThaiDon_VaiTro CHECK (
        VaiTroNguoiThucHien IN ('KHACH_HANG', 'NHAN_VIEN', 'ADMIN', 'SYSTEM')
    )
);
GO

-- Bảng 21: AuditLog
CREATE TABLE dbo.AuditLog (
    MaAudit             INT IDENTITY(1,1) NOT NULL,
    MaNguoiDung         INT               NULL,
    HanhDong            VARCHAR(100)      NOT NULL,
    TenBangDoiTuong     VARCHAR(100)      NOT NULL,
    MaDoiTuong          VARCHAR(100)      NOT NULL,
    DuLieuTruoc         NVARCHAR(MAX)     NULL,
    DuLieuSau           NVARCHAR(MAX)     NULL,
    ThoiGianThucHien    DATETIME2(0)      NOT NULL CONSTRAINT DF_AuditLog_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_AuditLog PRIMARY KEY CLUSTERED (MaAudit)
);
GO

-- Bảng 23: HanhViNguoiDung (Quan sát hành vi UC35)
CREATE TABLE dbo.HanhViNguoiDung (
    MaHanhVi        INT IDENTITY(1,1) NOT NULL,
    MaNguoiDung     INT               NULL,
    MaSession       VARCHAR(100)      NULL,
    MaSanPham       INT               NOT NULL,
    MaDon           INT               NULL,
    LoaiHanhVi      VARCHAR(30)       NOT NULL,
    DiemTrongSo     INT               NOT NULL,
    ThoiGianTao     DATETIME2(0)      NOT NULL CONSTRAINT DF_HanhViNguoiDung_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_HanhViNguoiDung PRIMARY KEY CLUSTERED (MaHanhVi),
    CONSTRAINT CK_HanhViNguoiDung_Loai CHECK (
        LoaiHanhVi IN ('VIEW', 'WISHLIST', 'UN_WISHLIST', 'ADD_TO_CART', 'RENT')
    ),
    CONSTRAINT CK_HanhViNguoiDung_DinhDanh CHECK (
        MaNguoiDung IS NOT NULL OR MaSession IS NOT NULL
    ),
    CONSTRAINT CK_HanhViNguoiDung_DonRent CHECK (
        (LoaiHanhVi = 'RENT' AND MaDon IS NOT NULL)
        OR (LoaiHanhVi <> 'RENT' AND MaDon IS NULL)
    )
);
GO

-- Bảng 24: HoSoSoThichNguoiDung (Hồ sơ sở thích cá nhân hóa UC35/UC36)
CREATE TABLE dbo.HoSoSoThichNguoiDung (
    MaHoSo                  INT IDENTITY(1,1) NOT NULL,
    MaNguoiDung             INT               NOT NULL,
    MaDanhMucYeuThich       INT               NULL,
    MaThuongHieuYeuThich    INT               NULL,
    TongDiemSoThich         DECIMAL(18,2)     NOT NULL CONSTRAINT DF_HoSoSoThich_TongDiem DEFAULT 0,
    ThoiGianCapNhat         DATETIME2(0)      NOT NULL CONSTRAINT DF_HoSoSoThich_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_HoSoSoThichNguoiDung PRIMARY KEY CLUSTERED (MaHoSo),
    CONSTRAINT UQ_HoSoSoThichNguoiDung_MaNguoiDung UNIQUE (MaNguoiDung)
);
GO

-- Bảng 33: GoiYSanPhamNguoiDung (Danh sách gợi ý cá nhân hóa lưu cho UC36)
CREATE TABLE dbo.GoiYSanPhamNguoiDung (
    MaGoiY          INT IDENTITY(1,1) NOT NULL,
    MaNguoiDung     INT               NOT NULL,
    MaSanPham       INT               NOT NULL,
    ThuTu           INT               NOT NULL,
    DiemPhuHop      DECIMAL(10,4)     NOT NULL CONSTRAINT DF_GoiYSanPham_Diem DEFAULT 0,
    NhomGoiY        VARCHAR(20)       NOT NULL,
    LyDoGoiY        NVARCHAR(255)     NULL,
    ThoiGianCapNhat DATETIME2(0)      NOT NULL CONSTRAINT DF_GoiYSanPham_ThoiGian DEFAULT GETDATE(),
    CONSTRAINT PK_GoiYSanPhamNguoiDung PRIMARY KEY CLUSTERED (MaGoiY),
    CONSTRAINT UQ_GoiYSanPham_NguoiDung_SanPham UNIQUE (MaNguoiDung, MaSanPham),
    CONSTRAINT CK_GoiYSanPham_ThuTu CHECK (ThuTu >= 1),
    CONSTRAINT CK_GoiYSanPham_Nhom CHECK (NhomGoiY IN ('PREFERENCE', 'DISCOVERY'))
);
GO

PRINT N'Hoàn tất 01_schema.sql: Đã tạo thành công 33 bảng.';
GO

/* ======================== PHẦN 2: 02_constraints_indexes.sql ======================== */

/* ============================================================================
   HỆ THỐNG CHO THUÊ MÁY ẢNH & THIẾT BỊ QUAY PHIM - CINELENS STUDIO
   TỆP 02: KHÓA NGOẠI TIÊU CHUẨN, 8 KHÓA NGOẠI GHÉP (COMPOSITE FKs),
           6 FILTERED UNIQUE INDEXES VÀ CHỈ MỤC HIỆU NĂNG TRUY VẤN
   ============================================================================ */

/* ============================================================================
   PHẦN A: KHÓA NGOẠI TIÊU CHUẨN (SINGLE-COLUMN FOREIGN KEYS)
   Quy chuẩn: ON DELETE NO ACTION ON UPDATE NO ACTION (tránh lỗi multiple cascade paths)
   ============================================================================ */

-- NguoiDung -> VaiTro
ALTER TABLE dbo.NguoiDung
    ADD CONSTRAINT FK_NguoiDung_VaiTro
    FOREIGN KEY (MaVaiTro) REFERENCES dbo.VaiTro(MaVaiTro);
GO

-- SanPham -> DanhMuc, ThuongHieu
ALTER TABLE dbo.SanPham
    ADD CONSTRAINT FK_SanPham_DanhMuc
    FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc(MaDanhMuc),
    CONSTRAINT FK_SanPham_ThuongHieu
    FOREIGN KEY (MaThuongHieu) REFERENCES dbo.ThuongHieu(MaThuongHieu);
GO

-- HinhAnhSanPham -> SanPham
ALTER TABLE dbo.HinhAnhSanPham
    ADD CONSTRAINT FK_HinhAnhSanPham_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

-- ThietBiVatLy -> SanPham
ALTER TABLE dbo.ThietBiVatLy
    ADD CONSTRAINT FK_ThietBiVatLy_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

-- LichSuBaoTri -> ThietBiVatLy, NguoiDung
ALTER TABLE dbo.LichSuBaoTri
    ADD CONSTRAINT FK_LichSuBaoTri_ThietBiVatLy
    FOREIGN KEY (MaThietBi) REFERENCES dbo.ThietBiVatLy(MaThietBi),
    CONSTRAINT FK_LichSuBaoTri_NguoiDung
    FOREIGN KEY (MaNguoiThucHien) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- GioHang -> NguoiDung
ALTER TABLE dbo.GioHang
    ADD CONSTRAINT FK_GioHang_NguoiDung
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- ChiTietGioHang -> GioHang, SanPham
ALTER TABLE dbo.ChiTietGioHang
    ADD CONSTRAINT FK_ChiTietGioHang_GioHang
    FOREIGN KEY (MaGioHang) REFERENCES dbo.GioHang(MaGioHang),
    CONSTRAINT FK_ChiTietGioHang_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

-- YeuThich -> NguoiDung, SanPham
ALTER TABLE dbo.YeuThich
    ADD CONSTRAINT FK_YeuThich_NguoiDung
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_YeuThich_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

-- DonThue -> NguoiDung
ALTER TABLE dbo.DonThue
    ADD CONSTRAINT FK_DonThue_NguoiDung
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- ChiTietDonThue -> DonThue, SanPham
ALTER TABLE dbo.ChiTietDonThue
    ADD CONSTRAINT FK_ChiTietDonThue_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_ChiTietDonThue_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

-- ChiTietDonThue_ThietBi -> ChiTietDonThue, ThietBiVatLy, NguoiDung
ALTER TABLE dbo.ChiTietDonThue_ThietBi
    ADD CONSTRAINT FK_ChiTietDonThue_ThietBi_ChiTietDon
    FOREIGN KEY (MaChiTietDon) REFERENCES dbo.ChiTietDonThue(MaChiTietDon),
    CONSTRAINT FK_ChiTietDonThue_ThietBi_ThietBiVatLy
    FOREIGN KEY (MaThietBi) REFERENCES dbo.ThietBiVatLy(MaThietBi),
    CONSTRAINT FK_ChiTietDonThue_ThietBi_NhanVien
    FOREIGN KEY (MaNhanVienGan) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- TaiLieuTam -> NguoiDung
ALTER TABLE dbo.TaiLieuTam
    ADD CONSTRAINT FK_TaiLieuTam_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- XacMinhKhachHang -> DonThue, NguoiDung (Khách & Nhân viên)
ALTER TABLE dbo.XacMinhKhachHang
    ADD CONSTRAINT FK_XacMinhKhachHang_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_XacMinhKhachHang_KhachHang
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_XacMinhKhachHang_NhanVien
    FOREIGN KEY (MaNhanVien) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- XacNhanDieuKhoan -> DonThue, NguoiDung, DieuKhoanThue
ALTER TABLE dbo.XacNhanDieuKhoan
    ADD CONSTRAINT FK_XacNhanDieuKhoan_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_XacNhanDieuKhoan_KhachHang
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_XacNhanDieuKhoan_DieuKhoan
    FOREIGN KEY (MaDieuKhoan) REFERENCES dbo.DieuKhoanThue(MaDieuKhoan);
GO

-- ThanhToan -> DonThue, ThanhToan (tự tham chiếu), NguoiDung
ALTER TABLE dbo.ThanhToan
    ADD CONSTRAINT FK_ThanhToan_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_ThanhToan_ThanhToanGoc
    FOREIGN KEY (MaThanhToanGoc) REFERENCES dbo.ThanhToan(MaThanhToan),
    CONSTRAINT FK_ThanhToan_NhanVien
    FOREIGN KEY (MaNhanVien) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- BienBanBanGiao -> DonThue, NguoiDung (Khách & Nhân viên), XacMinhKhachHang, XacNhanDieuKhoan
ALTER TABLE dbo.BienBanBanGiao
    ADD CONSTRAINT FK_BienBanBanGiao_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_BienBanBanGiao_KhachHang
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_BienBanBanGiao_NhanVien
    FOREIGN KEY (MaNhanVien) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_BienBanBanGiao_XacMinh
    FOREIGN KEY (MaXacMinh) REFERENCES dbo.XacMinhKhachHang(MaXacMinh),
    CONSTRAINT FK_BienBanBanGiao_XacNhanDieuKhoan
    FOREIGN KEY (MaXacNhanDieuKhoan) REFERENCES dbo.XacNhanDieuKhoan(MaXacNhanDieuKhoan);
GO

-- ChiTietBienBanThietBi -> BienBanBanGiao, ChiTietDonThue, ThietBiVatLy
ALTER TABLE dbo.ChiTietBienBanThietBi
    ADD CONSTRAINT FK_ChiTietBienBanThietBi_BienBan
    FOREIGN KEY (MaBienBan) REFERENCES dbo.BienBanBanGiao(MaBienBan),
    CONSTRAINT FK_ChiTietBienBanThietBi_ChiTietDon
    FOREIGN KEY (MaChiTietDon) REFERENCES dbo.ChiTietDonThue(MaChiTietDon),
    CONSTRAINT FK_ChiTietBienBanThietBi_ThietBiVatLy
    FOREIGN KEY (MaThietBi) REFERENCES dbo.ThietBiVatLy(MaThietBi);
GO

-- ChiTietPhuKienBanGiao -> ChiTietBienBanThietBi
ALTER TABLE dbo.ChiTietPhuKienBanGiao
    ADD CONSTRAINT FK_ChiTietPhuKienBanGiao_ChiTietBienBan
    FOREIGN KEY (MaChiTietBienBan) REFERENCES dbo.ChiTietBienBanThietBi(MaChiTietBienBan);
GO

-- ChiTietPhuKienTra -> ChiTietPhuKienBanGiao
ALTER TABLE dbo.ChiTietPhuKienTra
    ADD CONSTRAINT FK_ChiTietPhuKienTra_PhuKienBanGiao
    FOREIGN KEY (MaPhuKienBanGiao) REFERENCES dbo.ChiTietPhuKienBanGiao(MaPhuKienBanGiao);
GO

-- BaoCaoHuHong -> DonThue, ThietBiVatLy, ChiTietPhuKienTra, NguoiDung (Nhân viên & Admin)
ALTER TABLE dbo.BaoCaoHuHong
    ADD CONSTRAINT FK_BaoCaoHuHong_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_BaoCaoHuHong_ThietBiVatLy
    FOREIGN KEY (MaThietBi) REFERENCES dbo.ThietBiVatLy(MaThietBi),
    CONSTRAINT FK_BaoCaoHuHong_PhuKienTra
    FOREIGN KEY (MaPhuKienTra) REFERENCES dbo.ChiTietPhuKienTra(MaPhuKienTra),
    CONSTRAINT FK_BaoCaoHuHong_NhanVien
    FOREIGN KEY (MaNhanVien) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_BaoCaoHuHong_AdminDuyet
    FOREIGN KEY (MaAdminDuyet) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- ChiTietAnhBaoCaoHuHong -> BaoCaoHuHong
ALTER TABLE dbo.ChiTietAnhBaoCaoHuHong
    ADD CONSTRAINT FK_ChiTietAnhBaoCaoHuHong_BaoCao
    FOREIGN KEY (MaBaoCao) REFERENCES dbo.BaoCaoHuHong(MaBaoCao);
GO

-- DanhGia -> DonThue, SanPham, NguoiDung (Khách & Admin)
ALTER TABLE dbo.DanhGia
    ADD CONSTRAINT FK_DanhGia_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_DanhGia_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham),
    CONSTRAINT FK_DanhGia_KhachHang
    FOREIGN KEY (MaKhachHang) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_DanhGia_AdminDuyet
    FOREIGN KEY (MaAdminDuyet) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- ThongBao -> NguoiDung, DonThue
ALTER TABLE dbo.ThongBao
    ADD CONSTRAINT FK_ThongBao_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_ThongBao_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon);
GO

-- LichSuTrangThaiDon -> DonThue, NguoiDung
ALTER TABLE dbo.LichSuTrangThaiDon
    ADD CONSTRAINT FK_LichSuTrangThaiDon_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon),
    CONSTRAINT FK_LichSuTrangThaiDon_NguoiThucHien
    FOREIGN KEY (MaNguoiThucHien) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- AuditLog -> NguoiDung
ALTER TABLE dbo.AuditLog
    ADD CONSTRAINT FK_AuditLog_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung);
GO

-- HanhViNguoiDung -> NguoiDung, SanPham, DonThue
ALTER TABLE dbo.HanhViNguoiDung
    ADD CONSTRAINT FK_HanhViNguoiDung_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_HanhViNguoiDung_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham),
    CONSTRAINT FK_HanhViNguoiDung_DonThue
    FOREIGN KEY (MaDon) REFERENCES dbo.DonThue(MaDon);
GO

-- HoSoSoThichNguoiDung -> NguoiDung, DanhMuc, ThuongHieu
ALTER TABLE dbo.HoSoSoThichNguoiDung
    ADD CONSTRAINT FK_HoSoSoThich_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_HoSoSoThich_DanhMuc
    FOREIGN KEY (MaDanhMucYeuThich) REFERENCES dbo.DanhMuc(MaDanhMuc),
    CONSTRAINT FK_HoSoSoThich_ThuongHieu
    FOREIGN KEY (MaThuongHieuYeuThich) REFERENCES dbo.ThuongHieu(MaThuongHieu);
GO

-- GoiYSanPhamNguoiDung -> NguoiDung, SanPham
ALTER TABLE dbo.GoiYSanPhamNguoiDung
    ADD CONSTRAINT FK_GoiYSanPham_NguoiDung
    FOREIGN KEY (MaNguoiDung) REFERENCES dbo.NguoiDung(MaNguoiDung),
    CONSTRAINT FK_GoiYSanPham_SanPham
    FOREIGN KEY (MaSanPham) REFERENCES dbo.SanPham(MaSanPham);
GO

/* ============================================================================
   PHẦN B: 8 NHÓM KHÓA NGOẠI GHÉP TOÀN VẸN LIÊN BẢNG (SYS-01 MỤC 1.2)
   ============================================================================ */

-- [Composite FK #1] XacMinhKhachHang -> DonThue(MaDon, MaKhachHang)
ALTER TABLE dbo.XacMinhKhachHang
    ADD CONSTRAINT FK_Composite_XacMinh_Don_KhachHang
    FOREIGN KEY (MaDon, MaKhachHang) REFERENCES dbo.DonThue(MaDon, MaKhachHang);
GO

-- [Composite FK #2] BienBanBanGiao -> DonThue, XacMinhKhachHang, XacNhanDieuKhoan
ALTER TABLE dbo.BienBanBanGiao
    ADD CONSTRAINT FK_Composite_BienBan_Don_KhachHang
    FOREIGN KEY (MaDon, MaKhachHang) REFERENCES dbo.DonThue(MaDon, MaKhachHang),
    CONSTRAINT FK_Composite_BienBan_XacMinh_Don
    FOREIGN KEY (MaXacMinh, MaDon) REFERENCES dbo.XacMinhKhachHang(MaXacMinh, MaDon),
    CONSTRAINT FK_Composite_BienBan_DieuKhoan_Don
    FOREIGN KEY (MaXacNhanDieuKhoan, MaDon) REFERENCES dbo.XacNhanDieuKhoan(MaXacNhanDieuKhoan, MaDon);
GO

-- Bổ sung khóa ghép cho XacNhanDieuKhoan -> DonThue(MaDon, MaKhachHang)
ALTER TABLE dbo.XacNhanDieuKhoan
    ADD CONSTRAINT FK_Composite_XacNhanDieuKhoan_Don_KhachHang
    FOREIGN KEY (MaDon, MaKhachHang) REFERENCES dbo.DonThue(MaDon, MaKhachHang);
GO

-- [Composite FK #3] ChiTietBienBanThietBi -> BienBanBanGiao(MaBienBan, MaDon) & ChiTietDonThue(MaChiTietDon, MaDon, MaSanPham)
ALTER TABLE dbo.ChiTietBienBanThietBi
    ADD CONSTRAINT FK_Composite_CTBienBan_BienBan_Don
    FOREIGN KEY (MaBienBan, MaDon) REFERENCES dbo.BienBanBanGiao(MaBienBan, MaDon),
    CONSTRAINT FK_Composite_CTBienBan_CTDon_Don_SanPham
    FOREIGN KEY (MaChiTietDon, MaDon, MaSanPham) REFERENCES dbo.ChiTietDonThue(MaChiTietDon, MaDon, MaSanPham);
GO

-- [Composite FK #4] ChiTietBienBanThietBi -> ThietBiVatLy(MaThietBi, MaSanPham)
ALTER TABLE dbo.ChiTietBienBanThietBi
    ADD CONSTRAINT FK_Composite_CTBienBan_ThietBi_SanPham
    FOREIGN KEY (MaThietBi, MaSanPham) REFERENCES dbo.ThietBiVatLy(MaThietBi, MaSanPham);
GO

-- [Composite FK #5] ChiTietPhuKienTra & BaoCaoHuHong
ALTER TABLE dbo.ChiTietPhuKienTra
    ADD CONSTRAINT FK_Composite_CTPhuKienTra_PKBanGiao_CTBB
    FOREIGN KEY (MaPhuKienBanGiao, MaChiTietBienBan) REFERENCES dbo.ChiTietPhuKienBanGiao(MaPhuKienBanGiao, MaChiTietBienBan),
    CONSTRAINT FK_Composite_CTPhuKienTra_CTBB_Don
    FOREIGN KEY (MaChiTietBienBan, MaDon) REFERENCES dbo.ChiTietBienBanThietBi(MaChiTietBienBan, MaDon);
GO

ALTER TABLE dbo.BaoCaoHuHong
    ADD CONSTRAINT FK_Composite_BaoCao_CTBienBan_Don_ThietBi
    FOREIGN KEY (MaDon, MaThietBi) REFERENCES dbo.ChiTietBienBanThietBi(MaDon, MaThietBi),
    CONSTRAINT FK_Composite_BaoCao_CTPhuKienTra_Don
    FOREIGN KEY (MaPhuKienTra, MaDon) REFERENCES dbo.ChiTietPhuKienTra(MaPhuKienTra, MaDon);
GO

-- [Composite FK #6] ThanhToan -> ThanhToan(MaThanhToan, MaDon)
ALTER TABLE dbo.ThanhToan
    ADD CONSTRAINT FK_Composite_ThanhToan_Goc_Don
    FOREIGN KEY (MaThanhToanGoc, MaDon) REFERENCES dbo.ThanhToan(MaThanhToan, MaDon);
GO

-- [Composite FK #7] DanhGia -> DonThue(MaDon, MaKhachHang) & ChiTietDonThue(MaDon, MaSanPham)
ALTER TABLE dbo.DanhGia
    ADD CONSTRAINT FK_Composite_DanhGia_Don_KhachHang
    FOREIGN KEY (MaDon, MaKhachHang) REFERENCES dbo.DonThue(MaDon, MaKhachHang),
    CONSTRAINT FK_Composite_DanhGia_Don_SanPham
    FOREIGN KEY (MaDon, MaSanPham) REFERENCES dbo.ChiTietDonThue(MaDon, MaSanPham);
GO

-- [Composite FK #8] ChiTietDonThue_ThietBi -> ChiTietDonThue(MaChiTietDon, MaSanPham) & ThietBiVatLy(MaThietBi, MaSanPham)
ALTER TABLE dbo.ChiTietDonThue_ThietBi
    ADD CONSTRAINT FK_Composite_CTDonTB_CTDon_SanPham
    FOREIGN KEY (MaChiTietDon, MaSanPham) REFERENCES dbo.ChiTietDonThue(MaChiTietDon, MaSanPham),
    CONSTRAINT FK_Composite_CTDonTB_ThietBi_SanPham
    FOREIGN KEY (MaThietBi, MaSanPham) REFERENCES dbo.ThietBiVatLy(MaThietBi, MaSanPham);
GO

/* ============================================================================
   PHẦN C: 6 NHÓM FILTERED UNIQUE INDEXES CHỐNG TRÙNG LẶP NGHIỆP VỤ (SYS-06 MỤC 6.2)
   ============================================================================ */

-- [Filtered Unique Index #1] Mỗi đơn chỉ có tối đa 01 khoản thu hiệu lực (PENDING/PAID) cho mỗi loại phí
CREATE UNIQUE NONCLUSTERED INDEX UX_ThanhToan_Don_LoaiPhi_HieuLuc
    ON dbo.ThanhToan (MaDon, LoaiThanhToan)
    WHERE LoaiThanhToan IN ('ONLINE_35_PERCENT', 'IN_STORE_65_PERCENT', 'LATE_FEE', 'COMPENSATION_FEE')
      AND TrangThai IN ('PENDING', 'PAID');
GO

-- [Filtered Unique Index #2] Chống gán trùng cùng thiết bị vật lý 2 lần vào 1 dòng đơn thuê
CREATE UNIQUE NONCLUSTERED INDEX UX_ChiTietDonThue_ThietBi_DangGiuCho
    ON dbo.ChiTietDonThue_ThietBi (MaChiTietDon, MaThietBi)
    WHERE TrangThaiGan = 'ASSIGNED' AND NhaGiuChoLuc IS NULL;
GO

-- [Filtered Unique Index #3A & #3B] Chống lập trùng báo cáo sự cố cho cùng thiết bị/loại lỗi hoặc cùng phụ kiện trả
CREATE UNIQUE NONCLUSTERED INDEX UX_BaoCaoHuHong_Don_ThietBi_LoaiSuCo
    ON dbo.BaoCaoHuHong (MaDon, MaThietBi, LoaiSuCo)
    WHERE MaThietBi IS NOT NULL;
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_BaoCaoHuHong_Don_PhuKienTra
    ON dbo.BaoCaoHuHong (MaDon, MaPhuKienTra)
    WHERE MaPhuKienTra IS NOT NULL;
GO

-- [Filtered Unique Index #4] Tại mọi thời điểm chỉ tồn tại duy nhất 01 phiên bản điều khoản ACTIVE
CREATE UNIQUE NONCLUSTERED INDEX UX_DieuKhoanThue_ActiveOnly
    ON dbo.DieuKhoanThue (TrangThai)
    WHERE TrangThai = 'ACTIVE';
GO

-- [Filtered Unique Index #5] Chống mở 02 phiếu bảo trì đang mở cùng lúc cho 1 thiết bị
CREATE UNIQUE NONCLUSTERED INDEX UX_LichSuBaoTri_ThietBi_DangMo
    ON dbo.LichSuBaoTri (MaThietBi)
    WHERE NgayKetThuc IS NULL;
GO

-- [Filtered Unique Index #6A & #6B] Chống ghi lặp điểm RENT và bảo đảm mỗi sản phẩm chỉ có tối đa 1 ảnh đại diện chính
CREATE UNIQUE NONCLUSTERED INDEX UX_HanhViNguoiDung_Rent_Don_SanPham
    ON dbo.HanhViNguoiDung (MaDon, MaSanPham, LoaiHanhVi)
    WHERE LoaiHanhVi = 'RENT' AND MaDon IS NOT NULL;
GO

CREATE UNIQUE NONCLUSTERED INDEX UX_HinhAnhSanPham_AnhChinh
    ON dbo.HinhAnhSanPham (MaSanPham)
    WHERE LaAnhChinh = 1;
GO

/* ============================================================================
   PHẦN D: CHỈ MỤC TỐI ƯU HIỆU NĂNG TRUY VẤN (SWEEP-LINE, BACKGROUND JOBS, AI)
   ============================================================================ */

CREATE NONCLUSTERED INDEX IX_DonThue_SweepLine_TrangThai_Ngay
    ON dbo.DonThue (TrangThaiDon, NgayNhan, NgayTra)
    INCLUDE (MaKhachHang, TrangThaiBanGiao, ThoiGianHetHanThanhToan);
GO

CREATE NONCLUSTERED INDEX IX_DonThue_KhachHang_ThoiGianTao
    ON dbo.DonThue (MaKhachHang, ThoiGianTao DESC);
GO

CREATE NONCLUSTERED INDEX IX_ChiTietDonThue_ThietBi_ActiveSerial
    ON dbo.ChiTietDonThue_ThietBi (MaThietBi, TrangThaiGan, NhaGiuChoLuc)
    INCLUDE (MaChiTietDon, MaSanPham);
GO

CREATE NONCLUSTERED INDEX IX_ThietBiVatLy_SanPham_TrangThai
    ON dbo.ThietBiVatLy (MaSanPham, TrangThaiVatLy, DaXoaMem)
    INCLUDE (SoSerial);
GO

CREATE NONCLUSTERED INDEX IX_TaiLieuTam_Cleanup
    ON dbo.TaiLieuTam (HetHanLuc, DaSuDung);
GO

CREATE NONCLUSTERED INDEX IX_XacMinhKhachHang_TrangThaiTaiLen
    ON dbo.XacMinhKhachHang (TrangThaiTaiLen, MaDon);
GO

CREATE NONCLUSTERED INDEX IX_HanhViNguoiDung_NguoiDung_ThoiGian
    ON dbo.HanhViNguoiDung (MaNguoiDung, ThoiGianTao DESC)
    INCLUDE (MaSanPham, LoaiHanhVi, DiemTrongSo);
GO

CREATE NONCLUSTERED INDEX IX_ThongBao_NguoiDung_DaDoc
    ON dbo.ThongBao (MaNguoiDung, DaDoc, ThoiGianTao DESC);
GO

PRINT N'Hoàn tất 02_constraints_indexes.sql: Đã áp dụng toàn bộ Khóa ngoại ghép và Filtered Unique Indexes.';
GO

/* ======================== PHẦN 3: 03_seed_data.sql ======================== */

/* ============================================================================
   HỆ THỐNG CHO THUÊ MÁY ẢNH & THIẾT BỊ QUAY PHIM - CINELENS STUDIO
   TỆP 03: DỮ LIỆU KHỞI TẠO (SEED DATA) ĐỒNG BỘ FRONTEND & ĐẦY ĐỦ 8 LUỒNG ĐƠN
   Lưu ý: Mật khẩu chung của toàn bộ tài khoản mẫu là: 123456
   ============================================================================ */

SET NOCOUNT ON;
GO

DECLARE @Now            DATETIME2(0) = GETDATE();
DECLARE @Today          DATE         = CAST(@Now AS DATE);
DECLARE @Yesterday      DATE         = DATEADD(DAY, -1, @Today);
DECLARE @TwoDaysAgo     DATE         = DATEADD(DAY, -2, @Today);
DECLARE @ThreeDaysAgo   DATE         = DATEADD(DAY, -3, @Today);
DECLARE @FourDaysAgo    DATE         = DATEADD(DAY, -4, @Today);
DECLARE @FiveDaysAgo    DATE         = DATEADD(DAY, -5, @Today);
DECLARE @Tomorrow       DATE         = DATEADD(DAY, 1, @Today);
DECLARE @InTwoDays      DATE         = DATEADD(DAY, 2, @Today);
DECLARE @InThreeDays    DATE         = DATEADD(DAY, 3, @Today);
DECLARE @InFiveDays     DATE         = DATEADD(DAY, 5, @Today);

DECLARE @T_5DaysAgo     DATETIME2(0) = DATEADD(DAY, -5, @Now);
DECLARE @T_4DaysAgo_Ret DATETIME2(0) = DATEADD(HOUR, 17, CAST(@FourDaysAgo AS DATETIME2(0)));
DECLARE @T_3DaysAgo     DATETIME2(0) = DATEADD(DAY, -3, @Now);
DECLARE @T_2DaysAgo     DATETIME2(0) = DATEADD(DAY, -2, @Now);
DECLARE @T_Yesterday_HO DATETIME2(0) = DATEADD(MINUTE, 565, CAST(@Yesterday AS DATETIME2(0))); -- 09:25 hôm qua
DECLARE @T_1HourAgo     DATETIME2(0) = DATEADD(HOUR, -1, @Now);
DECLARE @T_30MinsLater  DATETIME2(0) = DATEADD(MINUTE, 28, @Now);

-- Bcrypt hash (cost 10) của chuỗi mật khẩu mẫu: "123456"
DECLARE @PwdHash123456  VARCHAR(255) = '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy';
DECLARE @TermsHashV1    CHAR(64)     = 'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3e54c2198d4b2f6a183c0f912';

/* ============================================================================
   1. VAI TRÒ (3 VAI TRÒ TĨNH RBAC)
   ============================================================================ */
SET IDENTITY_INSERT dbo.VaiTro ON;
INSERT INTO dbo.VaiTro (MaVaiTro, TenVaiTro, MoTa) VALUES
(1, 'ADMIN',      N'Quản trị viên hệ thống'),
(2, 'NHAN_VIEN',  N'Nhân viên vận hành cửa hàng'),
(3, 'KHACH_HANG', N'Khách hàng thuê thiết bị');
SET IDENTITY_INSERT dbo.VaiTro OFF;
GO

/* ============================================================================
   2. NGƯỜI DÙNG MẪU (MẬT KHẨU CHUNG: 123456)
   ============================================================================ */
DECLARE @PwdHash123456 VARCHAR(255) = '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy';

SET IDENTITY_INSERT dbo.NguoiDung ON;
INSERT INTO dbo.NguoiDung (MaNguoiDung, HoTen, Email, SoDienThoai, MatKhauHash, MaVaiTro, TrangThaiTaiKhoan, SoLanDangNhapSai, KhoaDenLuc, TokenVersion, ThoiGianTao) VALUES
(1, N'Lê Hoàng Nam',      'admin@cinelens.vn',       '0909000001', @PwdHash123456, 1, 'ACTIVE', 0, NULL, 1, '2026-01-01 08:00:00'),
(2, N'Trần Thu Hà',       'staff@cinelens.vn',       '0909000002', @PwdHash123456, 2, 'ACTIVE', 0, NULL, 1, '2026-01-05 08:00:00'),
(3, N'Nguyễn Minh Khang', 'khang.nguyen@gmail.com',  '0909123456', @PwdHash123456, 3, 'ACTIVE', 0, NULL, 1, '2026-02-10 09:30:00'),
(4, N'Phạm Thảo Vy',      'vy.pham@gmail.com',       '0918765432', @PwdHash123456, 3, 'ACTIVE', 0, NULL, 1, '2026-03-02 14:15:00'),
(5, N'Đặng Quốc Bảo',     'bao.dang@gmail.com',      '0939555666', @PwdHash123456, 3, 'ACTIVE', 0, NULL, 1, '2026-03-15 10:00:00');
SET IDENTITY_INSERT dbo.NguoiDung OFF;
GO

/* ============================================================================
   3. CẤU HÌNH HỆ THỐNG (7 THAM SỐ BR-11)
   ============================================================================ */
SET IDENTITY_INSERT dbo.CauHinhHeThong ON;
INSERT INTO dbo.CauHinhHeThong (MaCauHinh, TenCauHinh, GiaTri, DonVi, MoTa, ThoiGianCapNhat) VALUES
(1, 'TyLeThanhToanOnline',     '35',    N'%',     N'Tỷ lệ thanh toán trước trực tuyến',        '2026-01-01 08:00:00'),
(2, 'ThoiGianGiuChoPhut',      '30',    N'Phút',  N'Thời gian giữ chỗ chờ thanh toán 35%',     '2026-01-01 08:00:00'),
(3, 'GioMoCua',                '08:00', N'HH:mm', N'Giờ mở cửa hàng',                         '2026-01-01 08:00:00'),
(4, 'GioChotNhanDonTrongNgay', '19:00', N'HH:mm', N'Giờ chốt nhận đơn thuê trong ngày',       '2026-01-01 08:00:00'),
(5, 'GioDongCua',              '20:00', N'HH:mm', N'Giờ đóng cửa / Hạn nhận máy',             '2026-01-01 08:00:00'),
(6, 'GioHanTraMay',            '20:00', N'HH:mm', N'Hạn trả thiết bị trước khi tính phí trễ', '2026-01-01 08:00:00'),
(7, 'HeSoPhatTre',             '1.5',   N'Lần',   N'Hệ số tính phí phạt trả trễ',             '2026-01-01 08:00:00');
SET IDENTITY_INSERT dbo.CauHinhHeThong OFF;
GO

/* ============================================================================
   4. ĐIỀU KHOẢN THUÊ PHIÊN BẢN 1.0 (BR-10 & PHỤ LỤC A)
   ============================================================================ */
SET IDENTITY_INSERT dbo.DieuKhoanThue ON;
INSERT INTO dbo.DieuKhoanThue (MaDieuKhoan, PhienBan, TieuDe, NoiDung, NoiDungHash, TrangThai, HieuLucTu) VALUES
(
    1,
    '1.0',
    N'ĐIỀU KHOẢN VÀ CAM KẾT THUÊ THIẾT BỊ (PHIÊN BẢN 1.0)',
    N'1. Thông tin và xác minh danh tính: Tôi cam kết thông tin đã cung cấp là đúng sự thật và ảnh CCCD đã tải lên là của chính tôi. Khi nhận thiết bị, tôi sẽ xuất trình CCCD bản gốc để nhân viên đối chiếu; cửa hàng không giữ lại CCCD gốc. Nếu thông tin trên CCCD gốc không khớp, cửa hàng có quyền từ chối bàn giao, đơn thuê sẽ bị hủy và khoản thanh toán trước 35% được hoàn lại. Nếu tôi chưa mang theo CCCD gốc, tôi có thể quay lại nhận thiết bị trong cùng ngày nhận trước 20:00; quá thời hạn này đơn thuê sẽ tự động bị hủy theo quy định tại mục 5.

2. Dữ liệu cá nhân: Ảnh CCCD của tôi được lưu bảo mật, chỉ người có thẩm quyền của cửa hàng được xem để đối chiếu danh tính và giải quyết tranh chấp (mỗi lần quản trị viên xem đều được ghi nhận), và bị xóa sau 30 ngày kể từ khi đơn thuê kết thúc hoặc bị hủy (đơn bị hủy do chưa thanh toán thì xóa sau 24 giờ).

3. Thanh toán: Tôi thanh toán trước 35% tiền thuê trực tuyến. Phần 65% tiền thuê còn lại được thanh toán tại cửa hàng trước khi nhận thiết bị. Chưa thanh toán đủ thì chưa được nhận thiết bị.

4. Hạn thanh toán: Đơn thuê được giữ chỗ trong 30 phút; quá thời hạn này mà chưa thanh toán thì đơn tự động bị hủy.

5. Thời hạn nhận máy và hủy đơn: Tôi cam kết đến cửa hàng nhận thiết bị trong khung giờ hoạt động (08:00 - 20:00) của ngày nhận đã đăng ký (các đơn đặt thuê trong ngày được tiếp nhận trước 19:00). Tôi có thể chủ động hủy đơn trước khi làm thủ tục nhận thiết bị tại quầy và được hoàn lại 100% khoản 35% đã thanh toán trước. Nếu quá 20:00 ngày nhận mà tôi không đến nhận thiết bị, đơn thuê sẽ tự động bị hủy và cửa hàng hoàn lại 100% khoản 35% tôi đã thanh toán trực tuyến. Trường hợp thủ tục bàn giao tại cửa hàng không thể hoàn tất do sự cố từ phía cửa hàng hoặc thiết bị không đáp ứng điều kiện bàn giao sau khi đã thu tiền, cửa hàng sẽ hủy đơn và hoàn trả toàn bộ các khoản tiền thuê đã thu của khách hàng, bao gồm khoản thanh toán trước 35% trực tuyến và khoản thanh toán 65% tại cửa hàng (nếu đã phát sinh). Sau khi đã nhận thiết bị, đơn không thể hủy.

6. Thời hạn trả máy: Tôi trả thiết bị trước 20:00 ngày trả. Nếu trả trễ, tôi trả phí trễ hạn bằng số ngày trễ (làm tròn lên theo từng chu kỳ 24 giờ) nhân với đơn giá thuê một ngày nhân hệ số 1,5. Phí trễ hạn phải được thanh toán trước khi hoàn tất đơn thuê.

7. Tình trạng thiết bị khi nhận: Tôi cùng nhân viên kiểm tra thiết bị và ký biên bản bàn giao ghi nhận tình trạng, mã Serial và phụ kiện. Biên bản này là căn cứ đối chiếu khi tôi trả thiết bị.

8. Trách nhiệm bảo quản: Tôi giữ gìn thiết bị, không tự ý tháo lắp hoặc sửa chữa, không cho người khác thuê lại hoặc mượn, và sử dụng đúng mục đích. Tôi chịu trách nhiệm đối với thiết bị trong suốt thời gian thuê.

9. Hư hỏng và mất mát: Khi trả máy, cửa hàng kiểm tra từng thiết bị và phụ kiện so với biên bản bàn giao. Nếu phát hiện hư hỏng, thiếu hoặc mất, cửa hàng lập báo cáo kèm bằng chứng (hình ảnh đối với trường hợp hư hỏng; biên bản bàn giao ban đầu và xác nhận sự cố đối với trường hợp mất) và xác định mức chi phí đền bù căn cứ theo chi phí sửa chữa thực tế (đối với thiết bị có thể phục hồi) hoặc giá trị thay thế hợp lý của thiết bị/phụ kiện tương đương (đối với thiết bị hư hỏng không thể phục hồi hoặc bị mất). Tôi có quyền xem bằng chứng và phản hồi trực tiếp; khi có tranh chấp, quản trị viên sẽ xem xét hồ sơ và quyết định mức đền bù cuối cùng.

10. Xác nhận điện tử: Việc tôi đánh dấu đồng ý và nhấn xác nhận trên giao diện thanh toán có giá trị ghi nhận tôi đã đọc, hiểu và đồng ý với toàn bộ điều khoản này. Hệ thống lưu lại mã phiên bản điều khoản, mã băm nội dung và thời điểm xác nhận gắn với tài khoản và đơn thuê của tôi để làm bằng chứng.',
    'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3e54c2198d4b2f6a183c0f912',
    'ACTIVE',
    '2026-01-01 00:00:00'
);
SET IDENTITY_INSERT dbo.DieuKhoanThue OFF;
GO

/* ============================================================================
   5. DANH MỤC & THƯƠNG HIỆU
   ============================================================================ */
SET IDENTITY_INSERT dbo.DanhMuc ON;
INSERT INTO dbo.DanhMuc (MaDanhMuc, TenDanhMuc, MoTa, TrangThai, ThoiGianTao) VALUES
(1, N'Máy ảnh Mirrorless',     N'Thân máy ảnh không gương lật Full-Frame và APS-C chuyên nghiệp', 'ACTIVE', '2026-01-01 08:00:00'),
(2, N'Ống kính (Lens)',        N'Ống kính góc rộng, đa dụng và chân dung khẩu độ lớn',            'ACTIVE', '2026-01-01 08:00:00'),
(3, N'Gimbal & Chống rung',    N'Tay cầm chống rung điện tử 3 trục cho máy ảnh và máy quay',        'ACTIVE', '2026-01-01 08:00:00'),
(4, N'Âm thanh & Micro',       N'Micro thu âm không dây và micro shotgun gắn máy',                  'ACTIVE', '2026-01-01 08:00:00'),
(5, N'Đèn & Phụ kiện Studio',  N'Đèn LED quay phim, thẻ nhớ tốc độ cao và bộ nguồn',               'ACTIVE', '2026-01-01 08:00:00');
SET IDENTITY_INSERT dbo.DanhMuc OFF;
GO

SET IDENTITY_INSERT dbo.ThuongHieu ON;
INSERT INTO dbo.ThuongHieu (MaThuongHieu, TenThuongHieu, QuocGia, MoTa, TrangThai) VALUES
(1, N'Sony',     N'Nhật Bản',   N'Hệ sinh thái máy ảnh Alpha và ống kính G Master hàng đầu', 'ACTIVE'),
(2, N'Canon',    N'Nhật Bản',   N'Hệ thống máy ảnh EOS R và ống kính L-Series chuẩn màu da', 'ACTIVE'),
(3, N'Fujifilm', N'Nhật Bản',   N'Máy ảnh dòng X thiết kế cổ điển với 19 giả lập màu phim',   'ACTIVE'),
(4, N'Sigma',    N'Nhật Bản',   N'Ống kính dòng Art sắc nét khẩu độ lớn cho đa ngàm',        'ACTIVE'),
(5, N'DJI',      N'Trung Quốc', N'Thiết bị chống rung Gimbal Ronin và truyền hình ảnh',      'ACTIVE'),
(6, N'Rode',     N'Úc',         N'Thiết bị thu âm không dây chuyên nghiệp cho nhà làm phim', 'ACTIVE');
SET IDENTITY_INSERT dbo.ThuongHieu OFF;
GO

/* ============================================================================
   6. SẢN PHẨM (8 MẪU THIẾT BỊ ĐỒNG BỘ MOCKDATABASE) & HÌNH ẢNH
   ============================================================================ */
SET IDENTITY_INSERT dbo.SanPham ON;
INSERT INTO dbo.SanPham (MaSanPham, TenSanPham, MaDanhMuc, MaThuongHieu, MoTa, ThongSoKyThuat, PhuKienTieuChuan, GiaThueNgay, GiaTriThietBi, TrangThaiSanPham, ThoiGianTao) VALUES
(1, N'Sony Alpha A7 IV (Body)', 1, 1,
    N'Cảm biến Full-Frame 33MP, quay 4K 60p 10-bit 4:2:2, lấy nét Real-time Eye AF.',
    N'Cảm biến: 33MP Exmor R CMOS Full-Frame' + CHAR(10) + N'Quay video: 4K 60p 10-bit 4:2:2, S-Cinetone' + CHAR(10) + N'Chống rung: 5 trục IBIS (5.5 stops)' + CHAR(10) + N'Khe thẻ: 1x CFexpress Type A / SD, 1x SD UHS-II',
    N'["Pin Sony NP-FZ100 (x2)","Sạc đôi BC-QZ1","Dây đeo máy Sony","Nắp đậy ngàm E-Mount","Túi chống sốc"]',
    450000, 52000000, 'ACTIVE', '2026-01-10 08:00:00'),

(2, N'Sony FE 24-70mm f/2.8 GM II', 2, 1,
    N'Ống kính zoom chuẩn G Master thế hệ II siêu nhẹ 695g, khẩu độ f/2.8 toàn dải.',
    N'Tiêu cự: 24-70mm | Khẩu độ: f/2.8 - f/22' + CHAR(10) + N'Động cơ lấy nét: 4x XD Linear Motors' + CHAR(10) + N'Đường kính Filter: 82mm' + CHAR(10) + N'Trọng lượng: 695g',
    N'["Hood che nắng ALC-SH168","Nắp trước 82mm","Nắp sau ngàm E","Filter UV bảo vệ 82mm","Túi đựng lens"]',
    380000, 46000000, 'ACTIVE', '2026-01-10 08:05:00'),

(3, N'Canon EOS R6 Mark II (Body)', 1, 2,
    N'Full-Frame 24.2MP, chụp liên tiếp 40fps, quay 4K 60p không crop, màu da Canon trung thực.',
    N'Cảm biến: 24.2MP Full-Frame CMOS' + CHAR(10) + N'Chụp liên tiếp: 40fps màn trập điện tử' + CHAR(10) + N'Quay video: 4K 60p oversampled từ 6K' + CHAR(10) + N'Chống rung: Lên đến 8 stops',
    N'["Pin Canon LP-E6NH (x2)","Sạc Canon LC-E6","Dây đeo Canon EOS","Nắp thân máy RF","Túi đựng máy"]',
    430000, 49000000, 'ACTIVE', '2026-01-12 08:00:00'),

(4, N'Canon RF 50mm f/1.2L USM', 2, 2,
    N'Ống kính chân dung huyền thoại dòng L với độ xóa phông mịn màng ở f/1.2.',
    N'Tiêu cự: 50mm | Khẩu độ: f/1.2 - f/16' + CHAR(10) + N'Ngàm: Canon RF' + CHAR(10) + N'Đường kính Filter: 77mm' + CHAR(10) + N'Chống chịu thời tiết: Chuẩn L-Series',
    N'["Hood ES-83","Nắp trước 77mm","Nắp sau RF","Filter UV 77mm","Túi nhung Canon"]',
    350000, 44000000, 'ACTIVE', '2026-01-12 08:10:00'),

(5, N'Fujifilm X-T5 (Body Bạc)', 1, 3,
    N'Cảm biến APS-C 40.2MP X-Trans CMOS 5 HR, 19 giả lập màu phim Fujifilm cổ điển.',
    N'Cảm biến: 40.2MP X-Trans CMOS 5 HR' + CHAR(10) + N'Quay video: 6.2K 30p 4:2:2 10-bit' + CHAR(10) + N'Chống rung: 5 trục 7 stops' + CHAR(10) + N'Trọng lượng: 557g',
    N'["Pin Fujifilm NP-W235 (x2)","Cáp sạc USB-C & Adapter","Dây đeo Fujifilm","Nắp body X-Mount","Túi chống sốc"]',
    340000, 38000000, 'ACTIVE', '2026-01-15 08:00:00'),

(6, N'Sigma 35mm f/1.4 DG DN Art (Sony E)', 2, 4,
    N'Ống kính góc rộng đa dụng dòng Art sắc nét ngay tại khẩu f/1.4 cho chụp sự kiện, đường phố.',
    N'Tiêu cự: 35mm | Khẩu độ: f/1.4 - f/16' + CHAR(10) + N'Ngàm: Sony E-Mount' + CHAR(10) + N'Đường kính Filter: 67mm' + CHAR(10) + N'Vòng chỉnh khẩu vật lý có khóa De-click',
    N'["Hood LH728-01","Nắp trước 67mm","Nắp sau Sony E","Filter bảo vệ 67mm","Hộp vải Sigma"]',
    220000, 18500000, 'ACTIVE', '2026-01-18 08:00:00'),

(7, N'DJI RS 3 Pro Combo', 3, 5,
    N'Gimbal tay cầm sợi carbon tải trọng 4.5kg, kèm bộ truyền hình ảnh Ronin Image Transmitter.',
    N'Tải trọng tối đa: 4.5kg' + CHAR(10) + N'Màn hình: OLED cảm ứng 1.8 inch' + CHAR(10) + N'Thời lượng pin: Lên đến 12 giờ' + CHAR(10) + N'Khóa trục tự động thế hệ 3',
    N'["Báng pin BG30","Chân đế Tripod mở rộng","Đế tháo nhanh Quick-Release","Bộ truyền hình ảnh RavenEye","Vali chống sốc DJI"]',
    260000, 19500000, 'ACTIVE', '2026-01-20 08:00:00'),

(8, N'Rode Wireless PRO (2 TX + 1 RX)', 4, 6,
    N'Hệ thống micro không dây 32-bit float ghi âm dự phòng 40 giờ, kèm 2 micro cài áo Lavalier II.',
    N'Thu âm nội bộ: 32-bit float (32GB mỗi TX)' + CHAR(10) + N'Khoảng cách truyền: 260m tầm nhìn thẳng' + CHAR(10) + N'Timecode tích hợp sẵn' + CHAR(10) + N'Hộp sạc thông minh kiêm truyền dữ liệu',
    N'["2 Bộ phát TX + 1 Bộ thu RX","Hộp sạc Charge Case PRO","2 Micro cài áo Lavalier II","3 Bông lọc gió lông thú","Cáp TRS 3.5mm & USB-C"]',
    180000, 9500000, 'ACTIVE', '2026-01-22 08:00:00');
SET IDENTITY_INSERT dbo.SanPham OFF;
GO

SET IDENTITY_INSERT dbo.HinhAnhSanPham ON;
INSERT INTO dbo.HinhAnhSanPham (MaHinhAnh, MaSanPham, DuongDanAnh, LaAnhChinh, ThuTuHienThi) VALUES
(1, 1, N'/uploads/products/sony-a7iv-main.svg',        1, 1),
(2, 2, N'/uploads/products/sony-2470gm2-main.svg',     1, 1),
(3, 3, N'/uploads/products/canon-r6m2-main.svg',       1, 1),
(4, 4, N'/uploads/products/canon-rf50l-main.svg',      1, 1),
(5, 5, N'/uploads/products/fujifilm-xt5-main.svg',     1, 1),
(6, 6, N'/uploads/products/sigma-35art-main.svg',      1, 1),
(7, 7, N'/uploads/products/dji-rs3pro-main.svg',       1, 1),
(8, 8, N'/uploads/products/rode-wirelesspro-main.svg', 1, 1);
SET IDENTITY_INSERT dbo.HinhAnhSanPham OFF;
GO

/* ============================================================================
   7. THIẾT BỊ VẬT LÝ THEO SERIAL (19 CÁ THỂ) & LỊCH SỬ BẢO TRÌ
   ============================================================================ */
SET IDENTITY_INSERT dbo.ThietBiVatLy ON;
INSERT INTO dbo.ThietBiVatLy (MaThietBi, MaSanPham, SoSerial, TrangThaiVatLy, TinhTrangNgoaiHinh, ThoiGianNhap, DaXoaMem) VALUES
(101, 1, 'SN-A7M4-001',    'AVAILABLE',   N'Ngoại hình 99%, sensor sạch',                  '2026-01-10 09:00:00', 0),
(102, 1, 'SN-A7M4-002',    'AVAILABLE',   N'Hoạt động ổn định, mới vệ sinh cảm biến',     '2026-01-10 09:00:00', 0),
(103, 1, 'SN-A7M4-003',    'MAINTENANCE', N'Đang bảo trì vệ sinh cảm biến định kỳ',       '2026-01-10 09:00:00', 0),
(201, 2, 'SN-2470GM2-001', 'AVAILABLE',   N'Kính trong không trầy xước',                  '2026-01-10 09:00:00', 0),
(202, 2, 'SN-2470GM2-002', 'AVAILABLE',   N'Kèm filter UV Hoya 82mm',                     '2026-01-10 09:00:00', 0),
(203, 2, 'SN-2470GM2-003', 'AVAILABLE',   N'Ngoại hình 98%',                              '2026-01-10 09:00:00', 0),
(301, 3, 'SN-R6M2-001',    'AVAILABLE',   N'Mới 99%, shutter count 4.200',                '2026-01-12 09:00:00', 0),
(302, 3, 'SN-R6M2-002',    'AVAILABLE',   N'Hoạt động hoàn hảo',                          '2026-01-12 09:00:00', 0),
(401, 4, 'SN-RF50L-001',   'AVAILABLE',   N'Thấu kính hoàn hảo',                          '2026-01-12 09:00:00', 0),
(402, 4, 'SN-RF50L-002',   'AVAILABLE',   N'Ngoại hình 98%',                              '2026-01-12 09:00:00', 0),
(501, 5, 'SN-XT5-001',     'AVAILABLE',   N'Bản màu bạc, ngoại hình đẹp',                 '2026-01-15 09:00:00', 0),
(502, 5, 'SN-XT5-002',     'AVAILABLE',   N'Hoạt động tốt, chờ xử lý báo cáo trầy vỏ',    '2026-01-15 09:00:00', 0),
(601, 6, 'SN-SIG35-001',   'AVAILABLE',   N'Kính đẹp, vòng khẩu mượt',                    '2026-01-18 09:00:00', 0),
(602, 6, 'SN-SIG35-002',   'AVAILABLE',   N'Hoạt động ổn định',                           '2026-01-18 09:00:00', 0),
(701, 7, 'SN-RS3P-001',    'AVAILABLE',   N'Đủ phụ kiện Combo',                           '2026-01-20 09:00:00', 0),
(702, 7, 'SN-RS3P-002',    'AVAILABLE',   N'Pin khỏe, động cơ êm',                        '2026-01-20 09:00:00', 0),
(801, 8, 'SN-RODE-001',    'AVAILABLE',   N'Đã kiểm tra đủ 2 TX + 1 RX',                  '2026-01-22 09:00:00', 0),
(802, 8, 'SN-RODE-002',    'AVAILABLE',   N'Hoạt động tốt',                               '2026-01-22 09:00:00', 0),
(803, 8, 'SN-RODE-003',    'BROKEN',      N'Hỏng chân sạc hộp đựng, chờ linh kiện',       '2026-01-22 09:00:00', 0);
SET IDENTITY_INSERT dbo.ThietBiVatLy OFF;
GO

SET IDENTITY_INSERT dbo.LichSuBaoTri ON;
INSERT INTO dbo.LichSuBaoTri (MaBaoTri, MaThietBi, LyDoBaoTri, NgayBatDau, NgayKetThuc, KetQuaSuaChua, ChiPhiSuaChua, MaNguoiThucHien) VALUES
(1, 103, N'Vệ sinh cảm biến và kiểm tra màn trập định kỳ 20.000 shots', DATEADD(DAY, -1, GETDATE()), NULL, NULL, 350000, 2),
(2, 102, N'Cập nhật firmware v3.01 và căn chỉnh ngàm ống kính',         DATEADD(DAY, -15, GETDATE()), DATEADD(DAY, -13, GETDATE()), N'Hoàn tất cập nhật firmware, kiểm tra lấy nét chuẩn', 150000, 2);
SET IDENTITY_INSERT dbo.LichSuBaoTri OFF;
GO

/* ============================================================================
   8. GIỎ HÀNG & YÊU THÍCH
   ============================================================================ */
DECLARE @TodayDate DATE = CAST(GETDATE() AS DATE);

SET IDENTITY_INSERT dbo.GioHang ON;
INSERT INTO dbo.GioHang (MaGioHang, MaKhachHang, NgayNhanChung, NgayTraChung, ThoiGianCapNhat) VALUES
(1, 3, DATEADD(DAY, 2, @TodayDate), DATEADD(DAY, 3, @TodayDate), GETDATE()),
(2, 4, NULL, NULL, GETDATE()),
(3, 5, NULL, NULL, GETDATE());
SET IDENTITY_INSERT dbo.GioHang OFF;

SET IDENTITY_INSERT dbo.ChiTietGioHang ON;
INSERT INTO dbo.ChiTietGioHang (MaChiTietGio, MaGioHang, MaSanPham, SoLuong) VALUES
(1, 1, 5, 1);
SET IDENTITY_INSERT dbo.ChiTietGioHang OFF;

SET IDENTITY_INSERT dbo.YeuThich ON;
INSERT INTO dbo.YeuThich (MaYeuThich, MaKhachHang, MaSanPham, ThoiGianLuu) VALUES
(1, 3, 1, DATEADD(DAY, -5, GETDATE())),
(2, 3, 2, DATEADD(DAY, -2, GETDATE())),
(3, 4, 3, DATEADD(DAY, -3, GETDATE()));
SET IDENTITY_INSERT dbo.YeuThich OFF;
GO

/* ============================================================================
   9. DỮ LIỆU ĐƠN THUÊ ĐẦY ĐỦ 8 KỊCH BẢN NGHIỆP VỤ (ĐƠN #1 ĐẾN ĐƠN #8)
   ============================================================================ */
DECLARE @Now            DATETIME2(0) = GETDATE();
DECLARE @Today          DATE         = CAST(@Now AS DATE);
DECLARE @Yesterday      DATE         = DATEADD(DAY, -1, @Today);
DECLARE @TwoDaysAgo     DATE         = DATEADD(DAY, -2, @Today);
DECLARE @ThreeDaysAgo   DATE         = DATEADD(DAY, -3, @Today);
DECLARE @FourDaysAgo    DATE         = DATEADD(DAY, -4, @Today);
DECLARE @FiveDaysAgo    DATE         = DATEADD(DAY, -5, @Today);
DECLARE @Tomorrow       DATE         = DATEADD(DAY, 1, @Today);
DECLARE @InTwoDays      DATE         = DATEADD(DAY, 2, @Today);
DECLARE @InThreeDays    DATE         = DATEADD(DAY, 3, @Today);
DECLARE @InFiveDays     DATE         = DATEADD(DAY, 5, @Today);

DECLARE @T_5DaysAgo     DATETIME2(0) = DATEADD(DAY, -5, @Now);
DECLARE @T_4DaysAgo_HO  DATETIME2(0) = DATEADD(HOUR, 9, CAST(@FiveDaysAgo AS DATETIME2(0)));
DECLARE @T_4DaysAgo_Ret DATETIME2(0) = DATEADD(MINUTE, 1050, CAST(@FourDaysAgo AS DATETIME2(0))); -- 17:30
DECLARE @T_4DaysAgo     DATETIME2(0) = DATEADD(DAY, -4, @Now);
DECLARE @T_3DaysAgo     DATETIME2(0) = DATEADD(DAY, -3, @Now);
DECLARE @T_2DaysAgo     DATETIME2(0) = DATEADD(DAY, -2, @Now);
DECLARE @T_Yesterday_HO DATETIME2(0) = DATEADD(MINUTE, 565, CAST(@Yesterday AS DATETIME2(0)));   -- 09:25
DECLARE @T_1HourAgo     DATETIME2(0) = DATEADD(HOUR, -1, @Now);
DECLARE @T_30MinsLater  DATETIME2(0) = DATEADD(MINUTE, 28, @Now);
DECLARE @TermsHashV1    CHAR(64)     = 'a94a8fe5ccb19ba61c4c0873d391e987982fbbd3e54c2198d4b2f6a183c0f912';

-- 9.1 DonThue (8 đơn thuê đại diện toàn bộ vòng đời)
SET IDENTITY_INSERT dbo.DonThue ON;
INSERT INTO dbo.DonThue (
    MaDon, MaKhachHang, NgayNhan, NgayTra, SoNgayThue, TongTienThue, TrangThaiDon,
    ThoiGianTao, ThoiGianHetHanThanhToan, TyLeThanhToanApDung, HeSoPhatTreApDung,
    GioHanTraMayApDung, GioMoCuaApDung, GioDongCuaApDung, TrangThaiBanGiao,
    ThoiGianBatDauBanGiao, ThoiGianTiepNhanTra, GhiChuKhachHang, GhiChuNoiBo
) VALUES
-- Đơn #1: COMPLETED (Đã hoàn tất trọn vẹn)
(1, 3, @FiveDaysAgo, @FourDaysAgo, 2, 1660000, 'COMPLETED',
 @T_5DaysAgo, DATEADD(MINUTE, 30, @T_5DaysAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'COMPLETED',
 DATEADD(MINUTE, -10, @T_4DaysAgo_HO), @T_4DaysAgo_Ret, N'Thuê quay sự kiện khai trương showroom.', N'Đã quyết toán đầy đủ.'),

-- Đơn #2: RENTED (Đang thuê - Sẵn sàng cho UC21 tiếp nhận trả máy)
(2, 3, @Yesterday, @Tomorrow, 3, 780000, 'RENTED',
 @T_2DaysAgo, DATEADD(MINUTE, 30, @T_2DaysAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'COMPLETED',
 DATEADD(MINUTE, -10, @T_Yesterday_HO), NULL, N'Cần cân sẵn gimbal giúp mình nhé.', N'Đã cân bằng gimbal RS3 Pro.'),

-- Đơn #3: READY_FOR_PICKUP (Đã gán Serial - Sẵn sàng cho UC20 đối chiếu CCCD, thu 65% & bàn giao)
(3, 4, @Today, @Tomorrow, 2, 1560000, 'READY_FOR_PICKUP',
 @T_1HourAgo, DATEADD(MINUTE, 30, @T_1HourAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'NOT_STARTED',
 NULL, NULL, N'Mình ghé nhận lúc 14h chiều nay.', N'Đã kiểm tra đủ pin, nắp lens và thẻ nhớ trống.'),

-- Đơn #4: PENDING (Đã thanh toán 35% - Chờ Staff xác nhận & gán Serial Best-fit ở UC19)
(4, 3, @InThreeDays, @InFiveDays, 3, 1200000, 'PENDING',
 @T_1HourAgo, DATEADD(MINUTE, 30, @T_1HourAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'NOT_STARTED',
 NULL, NULL, N'Thuê quay phỏng vấn ngoài trời.', NULL),

-- Đơn #5: PENDING_PAYMENT (Chờ khách xác nhận điều khoản & thanh toán 35% ở UC11)
(5, 3, @InTwoDays, @InThreeDays, 2, 680000, 'PENDING_PAYMENT',
 @Now, @T_30MinsLater, 35.00, 1.50, '20:00', '08:00', '20:00', 'NOT_STARTED',
 NULL, NULL, N'Chụp bộ ảnh lookbook cuối tuần.', NULL),

-- Đơn #6: OVERDUE (Quá hạn trả máy - Test UC21/UC22 tính phí phạt LATE_FEE)
(6, 5, @ThreeDaysAgo, @Yesterday, 3, 2490000, 'OVERDUE',
 @T_4DaysAgo, DATEADD(MINUTE, 30, @T_4DaysAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'COMPLETED',
 DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), NULL, N'Quay MV ca nhạc ngoại cảnh.', N'Quá hạn trả máy từ 20:00 hôm qua.'),

-- Đơn #7: DAMAGE_REPORTED (Đang khiếu nại báo cáo hư hỏng - Test UC23 Admin duyệt tranh chấp)
(7, 4, @FourDaysAgo, @TwoDaysAgo, 3, 1020000, 'DAMAGE_REPORTED',
 @T_5DaysAgo, DATEADD(MINUTE, 30, @T_5DaysAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'COMPLETED',
 DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0))), N'Chụp du lịch Đà Lạt.', N'Phát hiện vết trầy sâu cạnh đáy thân máy X-T5.'),

-- Đơn #8: CANCELLED (Đã hủy trước bàn giao & hoàn 100% khoản 35% - Test UC31 đối soát hoàn tiền)
(8, 5, @InThreeDays, @InFiveDays, 3, 660000, 'CANCELLED',
 @T_2DaysAgo, DATEADD(MINUTE, 30, @T_2DaysAgo), 35.00, 1.50, '20:00', '08:00', '20:00', 'NOT_STARTED',
 NULL, NULL, N'Hủy do dời lịch chụp của khách hàng.', N'Đã hoàn lại 100% tiền cọc 35%.');
SET IDENTITY_INSERT dbo.DonThue OFF;

-- 9.2 ChiTietDonThue
SET IDENTITY_INSERT dbo.ChiTietDonThue ON;
INSERT INTO dbo.ChiTietDonThue (MaChiTietDon, MaDon, MaSanPham, SoLuong, DonGiaThue, ThanhTien) VALUES
(1,  1, 1, 1, 450000, 900000),
(2,  1, 2, 1, 380000, 760000),
(3,  2, 7, 1, 260000, 780000),
(4,  3, 3, 1, 430000, 860000),
(5,  3, 4, 1, 350000, 700000),
(6,  4, 6, 1, 220000, 660000),
(7,  4, 8, 1, 180000, 540000),
(8,  5, 5, 1, 340000, 680000),
(9,  6, 1, 1, 450000, 1350000),
(10, 6, 2, 1, 380000, 1140000),
(11, 7, 5, 1, 340000, 1020000),
(12, 8, 6, 1, 220000, 660000);
SET IDENTITY_INSERT dbo.ChiTietDonThue OFF;

-- 9.3 ChiTietDonThue_ThietBi (Gán Serial cho các đơn đã chuẩn bị / đang thuê / hoàn tất)
SET IDENTITY_INSERT dbo.ChiTietDonThue_ThietBi ON;
INSERT INTO dbo.ChiTietDonThue_ThietBi (MaLanGan, MaChiTietDon, MaThietBi, MaSanPham, TrangThaiGan, NgayGan, MaNhanVienGan, TinhTrangChuanBi, ThoiGianNhanLai, KetQuaKiemTra, GhiChuKiemTra, NhaGiuChoLuc) VALUES
(1, 1,  101, 1, 'ASSIGNED', @T_5DaysAgo, 2, N'Sensor sạch, đủ 2 pin',                        @T_4DaysAgo_Ret, 'NORMAL',  N'Đủ phụ kiện, hoạt động tốt', @T_4DaysAgo_Ret),
(2, 2,  201, 2, 'ASSIGNED', @T_5DaysAgo, 2, N'Kính trong, đủ hood',                          @T_4DaysAgo_Ret, 'NORMAL',  N'Thấu kính sạch',             @T_4DaysAgo_Ret),
(3, 3,  701, 7, 'ASSIGNED', @T_2DaysAgo, 2, N'Cân bằng sẵn, pin 100%',                       NULL,            NULL,      NULL,                          NULL),
(4, 4,  301, 3, 'ASSIGNED', @T_1HourAgo, 2, N'Ngoại hình 99%, đủ 2 pin LP-E6NH & sạc',       NULL,            NULL,      NULL,                          NULL),
(5, 5,  401, 4, 'ASSIGNED', @T_1HourAgo, 2, N'Thấu kính sạch, kèm filter UV 77mm',           NULL,            NULL,      NULL,                          NULL),
(6, 9,  102, 1, 'ASSIGNED', @T_4DaysAgo, 2, N'Ngoại hình 99%, kiểm tra đủ pin sạc',          NULL,            NULL,      NULL,                          NULL),
(7, 10, 202, 2, 'ASSIGNED', @T_4DaysAgo, 2, N'Kính sạch, kèm filter UV 82mm',                NULL,            NULL,      NULL,                          NULL),
(8, 11, 502, 5, 'ASSIGNED', @T_5DaysAgo, 2, N'Thân máy đẹp, không trầy xước',                DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0))), 'DAMAGED', N'Trầy xước sâu phần đáy thân máy', DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0))));
SET IDENTITY_INSERT dbo.ChiTietDonThue_ThietBi OFF;

-- 9.4 XacMinhKhachHang
SET IDENTITY_INSERT dbo.XacMinhKhachHang ON;
INSERT INTO dbo.XacMinhKhachHang (MaXacMinh, MaDon, MaKhachHang, AnhCCCD, TrangThaiTaiLen, TrangThaiXacMinh, ThoiGianTaiLen, ThoiGianXacMinh, MaNhanVien, GhiChu) VALUES
(1, 1, 3, '/private/cccd/order_1_khang.svg', 'UPLOADED', 'VERIFIED',             @T_5DaysAgo, @T_4DaysAgo_HO, 2, N'Đối chiếu CCCD gốc khớp thông tin'),
(2, 2, 3, '/private/cccd/order_2_khang.svg', 'UPLOADED', 'VERIFIED',             @T_2DaysAgo, @T_Yesterday_HO, 2, N'CCCD gốc hợp lệ'),
(3, 3, 4, '/private/cccd/order_3_vy.svg',    'UPLOADED', 'PENDING_VERIFICATION', @T_1HourAgo, NULL,           NULL, NULL),
(4, 4, 3, '/private/cccd/order_4_khang.svg', 'UPLOADED', 'PENDING_VERIFICATION', @T_1HourAgo, NULL,           NULL, NULL),
(5, 5, 3, '/private/cccd/order_5_khang.svg', 'UPLOADED', 'PENDING_VERIFICATION', @Now,        NULL,           NULL, NULL),
(6, 6, 5, '/private/cccd/order_6_bao.svg',   'UPLOADED', 'VERIFIED',             @T_4DaysAgo, DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), 2, N'Đã đối chiếu CCCD gốc'),
(7, 7, 4, '/private/cccd/order_7_vy.svg',    'UPLOADED', 'VERIFIED',             @T_5DaysAgo, DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), 2, N'Đã đối chiếu CCCD gốc'),
(8, 8, 5, '/private/cccd/order_8_bao.svg',   'UPLOADED', 'PENDING_VERIFICATION', @T_2DaysAgo, NULL,           NULL, N'Đơn đã hủy trước bàn giao');
SET IDENTITY_INSERT dbo.XacMinhKhachHang OFF;

-- 9.5 XacNhanDieuKhoan
SET IDENTITY_INSERT dbo.XacNhanDieuKhoan ON;
INSERT INTO dbo.XacNhanDieuKhoan (MaXacNhanDieuKhoan, MaDon, MaKhachHang, MaDieuKhoan, NoiDungHash, DaCuonDenCuoi, ThoiGianXacNhan) VALUES
(1, 1, 3, 1, @TermsHashV1, 1, @T_5DaysAgo),
(2, 2, 3, 1, @TermsHashV1, 1, @T_2DaysAgo),
(3, 3, 4, 1, @TermsHashV1, 1, @T_1HourAgo),
(4, 4, 3, 1, @TermsHashV1, 1, @T_1HourAgo),
(5, 6, 5, 1, @TermsHashV1, 1, @T_4DaysAgo),
(6, 7, 4, 1, @TermsHashV1, 1, @T_5DaysAgo),
(7, 8, 5, 1, @TermsHashV1, 1, @T_2DaysAgo);
SET IDENTITY_INSERT dbo.XacNhanDieuKhoan OFF;

-- 9.6 ThanhToan (Sổ tài chính bất biến Append-Only)
SET IDENTITY_INSERT dbo.ThanhToan ON;
INSERT INTO dbo.ThanhToan (MaThanhToan, MaDon, MaThanhToanGoc, LoaiThanhToan, SoTien, PhuongThuc, TrangThai, MaThamChieu, KhoaChongLap, ThoiGianTao, ThoiGianThanhToan, MaNhanVien, GhiChu) VALUES
(1,  1, NULL, 'ONLINE_35_PERCENT',   581000,  'Online',      'PAID', 'SIM-ONL-0001', 'PAY_1_35',    @T_5DaysAgo,    @T_5DaysAgo,    NULL, N'Thanh toán trước 35% online'),
(2,  1, NULL, 'IN_STORE_65_PERCENT', 1079000, 'ChuyenKhoan', 'PAID', 'POS-65-0001',  'PAY_1_65',    @T_4DaysAgo_HO, @T_4DaysAgo_HO, 2,    N'Thu đủ 65% tại cửa hàng'),
(3,  2, NULL, 'ONLINE_35_PERCENT',   273000,  'Online',      'PAID', 'SIM-ONL-0002', 'PAY_2_35',    @T_2DaysAgo,    @T_2DaysAgo,    NULL, N'Thanh toán trước 35% online'),
(4,  2, NULL, 'IN_STORE_65_PERCENT', 507000,  'TienMat',     'PAID', 'POS-65-0002',  'PAY_2_65',    @T_Yesterday_HO,@T_Yesterday_HO,2,    N'Thu tiền mặt 65% tại quầy'),
(5,  3, NULL, 'ONLINE_35_PERCENT',   546000,  'Online',      'PAID', 'SIM-ONL-0003', 'PAY_3_35',    @T_1HourAgo,    @T_1HourAgo,    NULL, N'Thanh toán trước 35% online'),
(6,  4, NULL, 'ONLINE_35_PERCENT',   420000,  'Online',      'PAID', 'SIM-ONL-0004', 'PAY_4_35',    @T_1HourAgo,    @T_1HourAgo,    NULL, N'Thanh toán trước 35% online'),
(7,  6, NULL, 'ONLINE_35_PERCENT',   871500,  'Online',      'PAID', 'SIM-ONL-0006', 'PAY_6_35',    @T_4DaysAgo,    @T_4DaysAgo,    NULL, N'Thanh toán trước 35% online'),
(8,  6, NULL, 'IN_STORE_65_PERCENT', 1618500, 'ChuyenKhoan', 'PAID', 'POS-65-0006',  'PAY_6_65',    DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), 2, N'Thu đủ 65% tại cửa hàng'),
(9,  7, NULL, 'ONLINE_35_PERCENT',   357000,  'Online',      'PAID', 'SIM-ONL-0007', 'PAY_7_35',    @T_5DaysAgo,    @T_5DaysAgo,    NULL, N'Thanh toán trước 35% online'),
(10, 7, NULL, 'IN_STORE_65_PERCENT', 663000,  'TienMat',     'PAID', 'POS-65-0007',  'PAY_7_65',    DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), 2, N'Thu đủ 65% tại cửa hàng'),
(11, 8, NULL, 'ONLINE_35_PERCENT',   231000,  'Online',      'PAID', 'SIM-ONL-0008', 'PAY_8_35',    @T_2DaysAgo,    @T_2DaysAgo,    NULL, N'Thanh toán trước 35% online'),
(12, 8, 11,   'RENTAL_REFUND',       231000,  'ChuyenKhoan', 'PAID', 'REF-0008-01',  'REF_8_35_01', @T_1HourAgo,    @T_1HourAgo,    2,    N'Hoàn 100% khoản 35% do khách hủy đơn trước bàn giao');
SET IDENTITY_INSERT dbo.ThanhToan OFF;

-- 9.7 BienBanBanGiao, ChiTietBienBanThietBi, ChiTietPhuKienBanGiao & ChiTietPhuKienTra
SET IDENTITY_INSERT dbo.BienBanBanGiao ON;
INSERT INTO dbo.BienBanBanGiao (MaBienBan, MaDon, MaKhachHang, MaNhanVien, MaXacMinh, MaXacNhanDieuKhoan, TrangThaiBienBan, KhachHangXacNhan, ThoiGianKhachXacNhan, NhanVienXacNhan, ThoiGianNhanVienXacNhan, ThoiGianBanGiao, GhiChu) VALUES
(1, 1, 3, 2, 1, 1, 'FINALIZED', 1, @T_4DaysAgo_HO,  1, @T_4DaysAgo_HO,  @T_4DaysAgo_HO,  N'Bàn giao đầy đủ thân máy Sony A7 IV và ống kính 24-70 GM II.'),
(2, 2, 3, 2, 2, 2, 'FINALIZED', 1, @T_Yesterday_HO, 1, @T_Yesterday_HO, @T_Yesterday_HO, N'Thiết bị cân chỉnh tốt, đã hướng dẫn khách khóa trục khi di chuyển.'),
(3, 6, 5, 2, 6, 5, 'FINALIZED', 1, DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), 1, DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), DATEADD(HOUR, 9, CAST(@ThreeDaysAgo AS DATETIME2(0))), N'Bàn giao combo quay phim Sony A7 IV + 24-70 GM II.'),
(4, 7, 4, 2, 7, 6, 'FINALIZED', 1, DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), 1, DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), DATEADD(HOUR, 10, CAST(@FourDaysAgo AS DATETIME2(0))), N'Thân máy Fujifilm X-T5 nguyên vẹn, không trầy xước lúc giao.');
SET IDENTITY_INSERT dbo.BienBanBanGiao OFF;

SET IDENTITY_INSERT dbo.ChiTietBienBanThietBi ON;
INSERT INTO dbo.ChiTietBienBanThietBi (MaChiTietBienBan, MaBienBan, MaChiTietDon, MaThietBi, MaDon, MaSanPham, TinhTrangThietBi) VALUES
(1, 1, 1,  101, 1, 1, N'Ngoại hình 99%, sensor sạch, hoạt động hoàn hảo.'),
(2, 1, 2,  201, 1, 2, N'Thấu kính trong suốt, vòng zoom mượt.'),
(3, 2, 3,  701, 2, 7, N'Ngoại hình nguyên vẹn, pin đầy 100%, động cơ hoạt động êm.'),
(4, 3, 9,  102, 6, 1, N'Thân máy đẹp, sensor sạch, đủ pin sạc.'),
(5, 3, 10, 202, 6, 2, N'Kính sạch không trầy, kèm filter UV.'),
(6, 4, 11, 502, 7, 5, N'Thân máy màu bạc đẹp nguyên vẹn, không trầy cấn.');
SET IDENTITY_INSERT dbo.ChiTietBienBanThietBi OFF;

SET IDENTITY_INSERT dbo.ChiTietPhuKienBanGiao ON;
INSERT INTO dbo.ChiTietPhuKienBanGiao (MaPhuKienBanGiao, MaChiTietBienBan, TenPhuKien, SoLuong, TinhTrang) VALUES
(1,  1, N'Pin Sony NP-FZ100',           2, N'Nguyên vẹn, sạc đầy'),
(2,  2, N'Hood che nắng ALC-SH168',      1, N'Nguyên vẹn'),
(3,  3, N'Báng pin BG30',               1, N'Đầy đủ, pin 100%'),
(4,  3, N'Chân đế Tripod mở rộng',      1, N'Đầy đủ'),
(5,  3, N'Đế tháo nhanh Quick-Release', 1, N'Đầy đủ'),
(6,  3, N'Bộ truyền hình ảnh RavenEye', 1, N'Đầy đủ'),
(7,  3, N'Vali chống sốc DJI',          1, N'Đầy đủ'),
(8,  4, N'Pin Sony NP-FZ100',           2, N'Đầy đủ'),
(9,  5, N'Filter UV bảo vệ 82mm',       1, N'Sạch đẹp'),
(10, 6, N'Pin Fujifilm NP-W235',        2, N'Đầy đủ');
SET IDENTITY_INSERT dbo.ChiTietPhuKienBanGiao OFF;

SET IDENTITY_INSERT dbo.ChiTietPhuKienTra ON;
INSERT INTO dbo.ChiTietPhuKienTra (MaPhuKienTra, MaPhuKienBanGiao, MaChiTietBienBan, MaDon, TenPhuKien, SoLuongBanGiao, SoLuongBinhThuong, SoLuongHuHong, SoLuongMat, GhiChu) VALUES
(1, 1,  1, 1, N'Pin Sony NP-FZ100',      2, 2, 0, 0, N'Hoàn trả đủ 2 viên pin'),
(2, 2,  2, 1, N'Hood che nắng ALC-SH168', 1, 1, 0, 0, N'Nguyên vẹn'),
(3, 10, 6, 7, N'Pin Fujifilm NP-W235',   2, 2, 0, 0, N'Đủ 2 pin bình thường');
SET IDENTITY_INSERT dbo.ChiTietPhuKienTra OFF;

-- 9.8 BaoCaoHuHong & ChiTietAnhBaoCaoHuHong (Đơn #7 đang DISPUTED để Admin xử lý UC23)
SET IDENTITY_INSERT dbo.BaoCaoHuHong ON;
INSERT INTO dbo.BaoCaoHuHong (
    MaBaoCao, MaDon, MaThietBi, MaPhuKienTra, LoaiSuCo, MoTa, MucDoThietHai,
    MucDenBuDeXuat, ChiPhiDenBu, PhanHoiKhachHang, LyDoKhieuNai, ThoiGianPhanHoi,
    TrangThaiBaoCao, MaNhanVien, MaAdminDuyet, ThoiGianTao, ThoiGianDuyet
) VALUES (
    1, 7, 502, NULL, 'TRAY_XUOC_NANG',
    N'Vết trầy xước sâu dài 3cm ở cạnh đáy hợp kim magie gần ngàm gắn tripod của thân máy Fujifilm X-T5 (SN-XT5-002).',
    'TRUNG_BINH',
    850000, NULL, 'DISPUTED',
    N'Khách cho rằng vết trầy nhỏ ở đáy máy không ảnh hưởng hoạt động, đề nghị giảm mức phí đền bù xuống 450.000đ.',
    DATEADD(MINUTE, 15, DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0)))),
    'DISPUTED', 2, NULL,
    DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0))), NULL
);
SET IDENTITY_INSERT dbo.BaoCaoHuHong OFF;

SET IDENTITY_INSERT dbo.ChiTietAnhBaoCaoHuHong ON;
INSERT INTO dbo.ChiTietAnhBaoCaoHuHong (MaAnh, MaBaoCao, DuongDanAnh, MoTaAnh, ThoiGianTaiLen) VALUES
(1, 1, '/uploads/damage-reports/xt5-002-bottom-scratch.svg', N'Ảnh chụp cận cảnh vết trầy cạnh đáy thân máy Fujifilm X-T5', DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0))));
SET IDENTITY_INSERT dbo.ChiTietAnhBaoCaoHuHong OFF;

/* ============================================================================
   10. ĐÁNH GIÁ, THÔNG BÁO, LỊCH SỬ TRẠNG THÁI, AUDIT LOG & GỢI Ý AI
   ============================================================================ */
SET IDENTITY_INSERT dbo.DanhGia ON;
INSERT INTO dbo.DanhGia (MaDanhGia, MaDon, MaSanPham, MaKhachHang, SoSao, NoiDung, TrangThaiDuyet, MaAdminDuyet, ThoiGianTao, ThoiGianDuyet) VALUES
(1, 1, 1, 3, 5, N'Máy Sony A7 IV mới đẹp, lấy nét rất nhanh và chính xác. Nhân viên kiểm tra máy kỹ càng trước khi giao.', 'APPROVED', 1, @T_2DaysAgo, @T_2DaysAgo),
(2, 1, 2, 3, 5, N'Ống kính 24-70 GM II nhẹ hơn đời cũ rất nhiều, chụp sự kiện cả ngày không mỏi tay.',                    'PENDING_APPROVAL', NULL, @T_1HourAgo, NULL);
SET IDENTITY_INSERT dbo.DanhGia OFF;

SET IDENTITY_INSERT dbo.ThongBao ON;
INSERT INTO dbo.ThongBao (MaThongBao, MaNguoiDung, MaDon, LoaiSuKien, TieuDe, NoiDung, DaDoc, ThoiGianTao) VALUES
(1, 3, 5, 'ORDER_CREATED',     N'Chờ thanh toán trước 35%',    N'Đơn thuê #DH-0005 đang giữ chỗ trong 30 phút. Vui lòng hoàn tất thanh toán 35% trực tuyến.', 0, @Now),
(2, 3, 4, 'PAYMENT_CONFIRMED', N'Đã tiếp nhận thanh toán 35%', N'Đơn thuê #DH-0004 đã thanh toán thành công 420.000 VNĐ và đang chờ cửa hàng xác nhận.', 1, @T_1HourAgo),
(3, 5, 6, 'ORDER_OVERDUE',     N'Cảnh báo đơn thuê quá hạn',    N'Đơn thuê #DH-0006 đã quá hạn trả máy từ 20:00 hôm qua. Vui lòng hoàn trả thiết bị sớm nhất.', 0, @T_1HourAgo),
(4, 4, 7, 'DAMAGE_DISPUTED',   N'Đã ghi nhận khiếu nại sự cố',  N'Khiếu nại của bạn về báo cáo sự cố đơn #DH-0007 đã được chuyển tới Quản trị viên xem xét.', 0, @T_2DaysAgo);
SET IDENTITY_INSERT dbo.ThongBao OFF;

SET IDENTITY_INSERT dbo.LichSuTrangThaiDon ON;
INSERT INTO dbo.LichSuTrangThaiDon (MaLichSu, MaDon, TrangThaiCu, TrangThaiMoi, MaNguoiThucHien, VaiTroNguoiThucHien, LyDoChuyen, ThoiGianChuyen) VALUES
(1, 1, NULL,               'COMPLETED',        2,    'NHAN_VIEN',  N'Hoàn tất đơn thuê mẫu #DH-0001', @T_4DaysAgo_Ret),
(2, 2, 'READY_FOR_PICKUP', 'RENTED',           2,    'NHAN_VIEN',  N'Hoàn tất đối chiếu CCCD, thu 65% và bàn giao thiết bị', @T_Yesterday_HO),
(3, 3, 'PREPARING',        'READY_FOR_PICKUP', 2,    'NHAN_VIEN',  N'Đã gán đủ Serial và kiểm tra phụ kiện sẵn sàng nhận', @T_1HourAgo),
(4, 4, 'PENDING_PAYMENT',  'PENDING',          3,    'KHACH_HANG', N'Khách hàng xác nhận điều khoản và thanh toán trước 35%', @T_1HourAgo),
(5, 5, NULL,               'PENDING_PAYMENT',  3,    'KHACH_HANG', N'Khởi tạo đơn thuê từ giỏ hàng', @Now),
(6, 6, 'RENTED',           'OVERDUE',          NULL, 'SYSTEM',     N'Quá mốc 20:00 ngày trả mà chưa tiếp nhận thiết bị', DATEADD(HOUR, 20, CAST(@Yesterday AS DATETIME2(0)))),
(7, 7, 'INSPECTION',       'DAMAGE_REPORTED',  2,    'NHAN_VIEN',  N'Lập báo cáo hư hỏng vỏ máy Fujifilm X-T5', DATEADD(HOUR, 16, CAST(@TwoDaysAgo AS DATETIME2(0)))),
(8, 8, 'PENDING',          'CANCELLED',        5,    'KHACH_HANG', N'Khách hàng chủ động hủy đơn trước khi bàn giao', @T_1HourAgo);
SET IDENTITY_INSERT dbo.LichSuTrangThaiDon OFF;

SET IDENTITY_INSERT dbo.AuditLog ON;
INSERT INTO dbo.AuditLog (MaAudit, MaNguoiDung, HanhDong, TenBangDoiTuong, MaDoiTuong, DuLieuTruoc, DuLieuSau, ThoiGianThucHien) VALUES
(1, 1, 'INIT_SYSTEM', 'CauHinhHeThong', '1', NULL, N'{"status":"initialized"}', '2026-01-01 08:00:00'),
(2, 2, 'REFUND',      'ThanhToan',      '12', N'{"MaThanhToanGoc":11}', N'{"SoTienHoan":231000}', @T_1HourAgo);
SET IDENTITY_INSERT dbo.AuditLog OFF;

SET IDENTITY_INSERT dbo.HanhViNguoiDung ON;
INSERT INTO dbo.HanhViNguoiDung (MaHanhVi, MaNguoiDung, MaSession, MaSanPham, MaDon, LoaiHanhVi, DiemTrongSo, ThoiGianTao) VALUES
(1, 3, NULL, 1, 1,    'RENT',        6, @T_5DaysAgo),
(2, 3, NULL, 2, 1,    'RENT',        6, @T_5DaysAgo),
(3, 3, NULL, 1, NULL, 'WISHLIST',    4, @T_5DaysAgo),
(4, 3, NULL, 2, NULL, 'WISHLIST',    4, @T_2DaysAgo),
(5, 3, NULL, 5, NULL, 'ADD_TO_CART', 5, @Now),
(6, 4, NULL, 3, NULL, 'VIEW',        1, @T_3DaysAgo),
(7, 4, NULL, 4, NULL, 'VIEW',        1, @T_3DaysAgo);
SET IDENTITY_INSERT dbo.HanhViNguoiDung OFF;

SET IDENTITY_INSERT dbo.HoSoSoThichNguoiDung ON;
INSERT INTO dbo.HoSoSoThichNguoiDung (MaHoSo, MaNguoiDung, MaDanhMucYeuThich, MaThuongHieuYeuThich, TongDiemSoThich, ThoiGianCapNhat) VALUES
(1, 3, 1, 1, 25.00, @Now),
(2, 4, 1, 2,  2.00, @Now);
SET IDENTITY_INSERT dbo.HoSoSoThichNguoiDung OFF;

SET IDENTITY_INSERT dbo.GoiYSanPhamNguoiDung ON;
INSERT INTO dbo.GoiYSanPhamNguoiDung (MaGoiY, MaNguoiDung, MaSanPham, ThuTu, DiemPhuHop, NhomGoiY, LyDoGoiY, ThoiGianCapNhat) VALUES
(1, 3, 6, 1, 0.9200, 'PREFERENCE', N'Tương thích ngàm Sony E-Mount với Sony A7 IV bạn đã thuê', @Now),
(2, 3, 7, 2, 0.8500, 'DISCOVERY',  N'Phụ kiện chống rung phổ biến cho bộ máy quay Sony',        @Now),
(3, 3, 8, 3, 0.7800, 'DISCOVERY',  N'Gợi ý thu âm chuyên nghiệp cho quay sự kiện',            @Now);
SET IDENTITY_INSERT dbo.GoiYSanPhamNguoiDung OFF;

PRINT N'Hoàn tất 03_seed_data.sql: Đã nạp đầy đủ dữ liệu khởi tạo cho toàn bộ 33 bảng.';
GO

/* ======================== PHẦN 4: 04_verification_tests.sql ======================== */

/* ============================================================================
   HỆ THỐNG CHO THUÊ MÁY ẢNH & THIẾT BỊ QUAY PHIM - CINELENS STUDIO
   TỆP 04: KỊCH BẢN KIỂM THỬ RÀNG BUỘC TOÀN VẸN & TỔNG HỢP DỮ LIỆU KHỞI TẠO
   ============================================================================ */


-- 1. Kiểm tra số lượng bảng và số bản ghi đã nạp
SELECT
    t.name AS TenBang,
    p.rows AS SoBanGhi
FROM sys.tables t
INNER JOIN sys.partitions p ON t.object_id = p.object_id AND p.index_id IN (0, 1)
ORDER BY t.name;
GO

-- 2. Kiểm tra danh sách 8 Khóa ngoại ghép (Composite Foreign Keys)
SELECT
    fk.name AS TenKhoaNgoaiGhep,
    OBJECT_NAME(fk.parent_object_id) AS BangCon,
    OBJECT_NAME(fk.referenced_object_id) AS BangCha,
    COUNT(fkc.constraint_column_id) AS SoCotGhep
FROM sys.foreign_keys fk
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
GROUP BY fk.name, fk.parent_object_id, fk.referenced_object_id
HAVING COUNT(fkc.constraint_column_id) >= 2
ORDER BY BangCon;
GO

-- 3. Kiểm tra danh sách Filtered Unique Indexes
SELECT
    OBJECT_NAME(object_id) AS TenBang,
    name AS TenFilteredUniqueIndex,
    filter_definition AS DieuKienLoc
FROM sys.indexes
WHERE is_unique = 1 AND has_filter = 1
ORDER BY TenBang;
GO

-- 4. Kiểm thử tự động các ràng buộc bảo vệ nghiệp vụ (Tất cả phải bị SQL Server chặn lại)
PRINT N'--- BẮT ĐẦU KIỂM THỬ CÁC RÀNG BUỘC BẢO VỆ DỮ LIỆU ---';

-- Test A: Chống tạo 2 khoản thu ONLINE_35_PERCENT ở trạng thái PAID trên cùng 1 đơn (Filtered Unique Index #1)
BEGIN TRY
    INSERT INTO dbo.ThanhToan (MaDon, LoaiThanhToan, SoTien, PhuongThuc, TrangThai, MaThamChieu, KhoaChongLap)
    VALUES (4, 'ONLINE_35_PERCENT', 420000, 'Online', 'PAID', 'TEST-DUP-PAY', 'TEST_KEY_DUP_PAY');
    PRINT N'[FAIL] Test A không chặn được giao dịch thu trùng!';
END TRY
BEGIN CATCH
    PRINT N'[PASS] Test A: Đã chặn thu trùng khoản phí hiệu lực trên cùng đơn (' + ERROR_MESSAGE() + N')';
END CATCH;

-- Test B: Chống gán sai mẫu sản phẩm vào chi tiết đơn thuê (Composite FK #8)
BEGIN TRY
    -- ChiTietDon 6 thuộc MaSanPham = 6 (Sigma 35mm), thử gán MaThietBi = 301 (Canon R6 II, MaSanPham = 3)
    INSERT INTO dbo.ChiTietDonThue_ThietBi (MaChiTietDon, MaThietBi, MaSanPham, TrangThaiGan, MaNhanVienGan)
    VALUES (6, 301, 3, 'ASSIGNED', 2);
    PRINT N'[FAIL] Test B không chặn được gán sai mẫu sản phẩm!';
END TRY
BEGIN CATCH
    PRINT N'[PASS] Test B: Đã chặn gán sai loại sản phẩm qua Composite FK (' + ERROR_MESSAGE() + N')';
END CATCH;

-- Test C: Chống hoàn tiền không có giao dịch gốc (CHECK CK_ThanhToan_LienKetGoc)
BEGIN TRY
    INSERT INTO dbo.ThanhToan (MaDon, MaThanhToanGoc, LoaiThanhToan, SoTien, PhuongThuc, TrangThai, MaThamChieu, KhoaChongLap)
    VALUES (4, NULL, 'RENTAL_REFUND', 100000, 'ChuyenKhoan', 'PAID', 'TEST-REF-NOGOC', 'TEST_KEY_REF_NOGOC');
    PRINT N'[FAIL] Test C không chặn được hoàn tiền thiếu MaThanhToanGoc!';
END TRY
BEGIN CATCH
    PRINT N'[PASS] Test C: Đã chặn hoàn tiền thiếu giao dịch gốc (' + ERROR_MESSAGE() + N')';
END CATCH;

-- Test D: Chống kích hoạt đồng thời 2 phiên bản điều khoản ACTIVE (Filtered Unique Index #4)
BEGIN TRY
    INSERT INTO dbo.DieuKhoanThue (PhienBan, TieuDe, NoiDung, NoiDungHash, TrangThai, HieuLucTu)
    VALUES ('2.0', N'Bản thử nghiệm', N'Nội dung thử nghiệm', 'b94a8fe5ccb19ba61c4c0873d391e987982fbbd3e54c2198d4b2f6a183c0f912', 'ACTIVE', GETDATE());
    PRINT N'[FAIL] Test D không chặn được 2 điều khoản ACTIVE!';
END TRY
BEGIN CATCH
    PRINT N'[PASS] Test D: Đã chặn kích hoạt 2 điều khoản ACTIVE cùng lúc (' + ERROR_MESSAGE() + N')';
END CATCH;

PRINT N'--- HOÀN TẤT KIỂM THỬ GIAI ĐOẠN B1 ---';
GO