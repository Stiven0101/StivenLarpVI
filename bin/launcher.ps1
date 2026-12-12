# StivenLVDK Launcher (antes StivenLarp) - escolhe console, gerador de quadros, multiplicador e preset, e abre o jogo.
# Aberto por "StivenLVDK Launcher.exe". Escreve so: data\7952987A\settings.ini (frame_generator e
# frame_generation), bin\sm86\dlssg_sm86.ini (Preset) e bin\launcher.json (ultimas escolhas).
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
$ErrorActionPreference = 'Stop'
$bin  = $PSScriptRoot
$here = Split-Path -Parent $bin
$settingsIni = Join-Path $here 'data\7952987A\settings.ini'
$sm86Ini     = Join-Path $bin 'sm86\dlssg_sm86.ini'
$stateFile   = Join-Path $bin 'launcher.json'
$appVersion  = '3.6'   # versao deste pacote: suba a cada Release (tag vX.Y no GitHub)
$releasesUrl = 'https://github.com/Stiven0101/StivenLVDK/releases/latest'

$state = @{ console = 'S'; mode = 'dlss'; mult = '4x'; preset = 'A' }
if (Test-Path $stateFile) {
    try { (Get-Content $stateFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $state[$_.Name] = $_.Value } } catch {}
}

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="StivenLVDK" Width="1120" Height="860" WindowStartupLocation="CenterScreen"
        WindowStyle="None" ResizeMode="CanMinimize" Background="#0B0B0F" BorderBrush="#2A2A36" BorderThickness="1"
        FontFamily="Segoe UI" Foreground="#F2F2F5">
  <!-- ETAPA 40: visual no estilo do launcher do VODKA (trilho lateral, cabecalho de pagina, cartoes planos,
       barra de acao embaixo), nas cores do StivenLVDK. As opcoes e as recomendacoes sao as mesmas de antes. -->
  <Window.Resources>
    <SolidColorBrush x:Key="Pink" Color="#FF2E88"/>
    <SolidColorBrush x:Key="PinkSoft" Color="#FF8CC2"/>
    <SolidColorBrush x:Key="Bg" Color="#0B0B0F"/>
    <SolidColorBrush x:Key="Elev" Color="#121218"/>
    <SolidColorBrush x:Key="Card" Color="#15151C"/>
    <SolidColorBrush x:Key="Line" Color="#2A2A36"/>
    <SolidColorBrush x:Key="Muted" Color="#A3A3B5"/>
    <SolidColorBrush x:Key="Subtle" Color="#7C7C8E"/>

    <Style x:Key="CardOption" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Margin" Value="0,0,10,10"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" Background="#18141A" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="14,11">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#5A2440"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="BorderBrush" Value="#FF2E88"/>
                <Setter TargetName="b" Property="Background" Value="#22121B"/>
              </Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.35"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Pill" TargetType="RadioButton" BasedOn="{StaticResource CardOption}">
      <Setter Property="Margin" Value="0,0,8,0"/>
      <Setter Property="MinWidth" Value="56"/>
      <Setter Property="HorizontalContentAlignment" Value="Center"/>
    </Style>

    <!-- item do trilho lateral -->
    <Style x:Key="Nav" TargetType="RadioButton">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#A3A3B5"/>
      <Setter Property="Margin" Value="0,0,0,4"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Grid>
              <Border x:Name="b" Background="Transparent" CornerRadius="6" Padding="14,9">
                <ContentPresenter/>
              </Border>
              <Border x:Name="bar" Width="3" HorizontalAlignment="Left" Margin="0,8" CornerRadius="2" Background="#FF2E88" Visibility="Hidden"/>
            </Grid>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#18141A"/></Trigger>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="#1E1219"/>
                <Setter TargetName="bar" Property="Visibility" Value="Visible"/>
                <Setter Property="Foreground" Value="#F2F2F5"/>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>

    <Style x:Key="Section" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Subtle}"/>
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="FontWeight" Value="Bold"/>
      <Setter Property="Margin" Value="0,2,0,10"/>
    </Style>
    <Style x:Key="Title" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>
    <Style x:Key="Hint" TargetType="TextBlock">
      <Setter Property="Foreground" Value="{StaticResource Muted}"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
      <Setter Property="Margin" Value="0,3,0,0"/>
    </Style>
    <Style x:Key="Panel" TargetType="Border">
      <Setter Property="Background" Value="{StaticResource Elev}"/>
      <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="CornerRadius" Value="10"/>
      <Setter Property="Padding" Value="18,16,8,8"/>
      <Setter Property="Margin" Value="0,0,0,14"/>
    </Style>
    <Style x:Key="Badge" TargetType="Border">
      <Setter Property="Background" Value="#FF2E88"/>
      <Setter Property="CornerRadius" Value="5"/>
      <Setter Property="Padding" Value="6,1"/>
      <Setter Property="VerticalAlignment" Value="Center"/>
    </Style>

    <!-- ETAPA 72: barrinha rosa de rolagem (Jogar e Correcoes realizadas); a rodinha do mouse continua rolando -->
    <Style x:Key="PinkBar" TargetType="ScrollBar">
      <Setter Property="Width" Value="6"/>
      <Setter Property="MinWidth" Value="6"/>
      <Setter Property="Margin" Value="0,6,6,8"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Border Background="#22FF2E88" CornerRadius="3">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border x:Name="T" Background="#FF2E88" CornerRadius="3" MinHeight="40"/>
                        <ControlTemplate.Triggers>
                          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8CC2"/></Trigger>
                          <Trigger Property="IsDragging" Value="True"><Setter TargetName="T" Property="Background" Value="#FF8CC2"/></Trigger>
                        </ControlTemplate.Triggers>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
              </Track>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Btn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#F2F2F5"/>
      <Setter Property="FontSize" Value="13"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="#18141A" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="14,9">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#FF2E88"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Foreground" Value="#A3A3B5"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" Background="Transparent" Width="46" Height="34">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#24161F"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid>
    <Grid.RowDefinitions>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="250"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- trilho lateral -->
    <Border x:Name="Rail" Grid.Row="0" Grid.Column="0" Background="{StaticResource Elev}" BorderBrush="{StaticResource Line}" BorderThickness="0,0,1,0">
      <Grid Margin="16,18,16,16">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="4,0,0,22">
          <Image x:Name="LogoImg" Height="122" HorizontalAlignment="Left" Margin="-8,-10,0,2" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock Text="NVIDIA RTX · AMD em teste" Foreground="{StaticResource Subtle}" FontSize="11.5" Margin="1,2,0,0"/>
        </StackPanel>
        <StackPanel Grid.Row="1">
          <RadioButton x:Name="NavPlay" GroupName="nav" Style="{StaticResource Nav}" IsChecked="True">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x25B6;" FontSize="11" Margin="0,2,12,0" Foreground="#FF2E88"/><TextBlock Text="Jogar" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavGraphics" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2699;" FontSize="13" Margin="0,0,11,0" Foreground="#FF8CC2"/><TextBlock Text="Gráficos Avançados" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavFixes" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2714;" FontSize="12" Margin="0,1,11,0" Foreground="#FF8CC2"/><TextBlock Text="Correções realizadas" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavAbout" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2139;" FontSize="13" Margin="0,0,12,0" Foreground="#FF8CC2"/><TextBlock Text="Sobre e créditos" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
          <RadioButton x:Name="NavGuide" GroupName="nav" Style="{StaticResource Nav}">
            <StackPanel Orientation="Horizontal"><TextBlock Text="&#x2691;" FontSize="13" Margin="0,0,11,0" Foreground="#FF8CC2"/><TextBlock Text="Orientações" FontSize="14" FontWeight="SemiBold"/></StackPanel>
          </RadioButton>
        </StackPanel>
        <StackPanel Grid.Row="2">
          <Button x:Name="UpdateBox" Cursor="Hand" Visibility="Collapsed" Margin="0,0,0,10">
            <Button.Template>
              <ControlTemplate TargetType="Button">
                <Border x:Name="b" Background="#22121B" BorderBrush="#FF2E88" BorderThickness="1" CornerRadius="8" Padding="12,8">
                  <StackPanel>
                    <TextBlock Text="{TemplateBinding Tag}" Foreground="#FF8CC2" FontWeight="Bold" FontSize="12.5" TextWrapping="Wrap"/>
                    <TextBlock Text="Clique para baixar no GitHub" Foreground="#A3A3B5" FontSize="11"/>
                  </StackPanel>
                </Border>
                <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#3A1A2C"/></Trigger></ControlTemplate.Triggers>
              </ControlTemplate>
            </Button.Template>
          </Button>
          <Border Background="#18141A" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="12,9">
            <TextBlock FontSize="12" Foreground="{StaticResource Muted}"><Run Text="StivenLVDK" Foreground="#FF8CC2" FontWeight="Bold"/><Run x:Name="VerRun" Text="" Foreground="#FF8CC2" FontWeight="Bold"/><LineBreak/><Run Text="Larp + VODKA · até 6x" Foreground="#7C7C8E" FontSize="11"/></TextBlock>
          </Border>
        </StackPanel>
      </Grid>
    </Border>

    <!-- area principal -->
    <Grid Grid.Row="0" Grid.Column="1">
      <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>

      <!-- barra de titulo (arrastar, minimizar, fechar) -->
      <Grid x:Name="TitleBar" Grid.Row="0" Background="Transparent" Height="34">
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
          <Button x:Name="BtnMin" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2014;" FontSize="12"/></Button>
          <Button x:Name="BtnClose" Style="{StaticResource WinBtn}"><TextBlock Text="&#x2715;" FontSize="12"/></Button>
        </StackPanel>
      </Grid>

      <!-- pagina Jogar -->
      <ScrollViewer x:Name="PagePlay" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Jogar" FontSize="30" FontWeight="Bold"/>
          <TextBlock x:Name="PlayHint" Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,20" Text="Feito para RTX séries 2000/3000/4000/5000, com suporte experimental a AMD. Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."/>
          <!-- ETAPA 74: aviso para placas que nao sao NVIDIA (o VODKA nao da suporte) -->
          <Border x:Name="GpuWarn" Background="#2A0F18" BorderBrush="#FF2E88" BorderThickness="1" CornerRadius="8" Padding="16,12" Margin="0,0,0,14" Visibility="Collapsed">
            <StackPanel>
              <TextBlock x:Name="GpuWarnTitle" Text="Sua placa de vídeo não é suportada" FontSize="15" FontWeight="SemiBold" Foreground="#FF8CC2"/>
              <TextBlock x:Name="GpuWarnText" Style="{StaticResource Hint}" FontSize="13"/>
              <TextBlock x:Name="GpuWarnMore" Style="{StaticResource Hint}" FontSize="13"><Run Text="Outras versões do Larp, por placa: "/><Hyperlink x:Name="GpuWarnLink" NavigateUri="https://github.com/larpcity/larp/releases" Foreground="#FF8CC2">github.com/larpcity/larp/releases</Hyperlink></TextBlock>
            </StackPanel>
          </Border>

          <!-- geracao de quadros -->
          <Border Style="{StaticResource Panel}">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <RadioButton x:Name="ModeDlss" GroupName="mode" Style="{StaticResource CardOption}">
                <Grid>
                  <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
                  <StackPanel>
                    <TextBlock Style="{StaticResource Title}" FontSize="17"><Run Text="MFG Super Motion"/><Run Text="  ·  DLSS Frame Generation" Foreground="#FF8CC2" FontSize="13"/></TextBlock>
                    <TextBlock Style="{StaticResource Hint}" Text="O DLSS Frame Generation da NVIDIA liberado nas RTX 2000 e 3000. Usa o movimento e a profundidade reais do jogo: a sensação de fluidez mais forte do StivenLVDK, até 6x."/>
                  </StackPanel>
                  <Border x:Name="DlssBadge" Grid.Column="1" Style="{StaticResource Badge}" VerticalAlignment="Top" Margin="12,2,0,0" Padding="9,3"><TextBlock Text="RECOMENDADO" FontSize="10.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border>
                </Grid>
              </RadioButton>

              <Border x:Name="PresetBox" Background="#100D11" BorderBrush="#2E1824" BorderThickness="1" CornerRadius="8" Padding="14,4,4,4" Margin="16,0,10,12">
                <StackPanel>
                  <TextBlock Style="{StaticResource Section}" Margin="0,8,0,8" Text="ESTILO DO MFG SUPER MOTION"/>
                  <UniformGrid Columns="2">
                    <RadioButton x:Name="PresetC" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <TextBlock Style="{StaticResource Title}" Text="Fluidez Máxima"/>
                        <TextBlock Style="{StaticResource Hint}" Text="O movimento mais liso possível. A imagem fica um pouco mais suave nas bordas e em fios finos."/>
                      </StackPanel>
                    </RadioButton>
                    <RadioButton x:Name="PresetA" GroupName="preset" Style="{StaticResource CardOption}">
                      <StackPanel>
                        <WrapPanel><TextBlock Style="{StaticResource Title}" Text="Fluidez alta, imagem mais limpa" Margin="0,0,8,0"/><Border Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                        <TextBlock Style="{StaticResource Hint}" Text="Modelo completo: fios, bordas e o personagem mais definidos, com movimento um pouco menos suave."/>
                      </StackPanel>
                    </RadioButton>
                  </UniformGrid>
                </StackPanel>
              </Border>

              <TextBlock x:Name="OtherGenTitle" Style="{StaticResource Section}" Text="OUTROS GERADORES"/>
              <UniformGrid x:Name="OtherGenGrid" Columns="2">
                <RadioButton x:Name="ModeNative" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="DLSS FG nativo" Margin="0,0,8,0"/><Border x:Name="NativeBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock x:Name="NativeHint" Style="{StaticResource Hint}" Text="Tem RTX 40 ou 50? Esta é a melhor opção possível: usa o Frame Generation nativo da sua placa, sem mods. RTX 50 até 6x, RTX 40 em 2x."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeMvfg" GroupName="mode" Style="{StaticResource CardOption}" Visibility="Collapsed">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="MVFG" Margin="0,0,8,0"/><Border Style="{StaticResource Badge}" Margin="0,2,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros do Larp, que não depende da marca da placa. Vai até 6x. Quanto menos, mais limpa a imagem."/>
                  </StackPanel>
                </RadioButton>
                <RadioButton x:Name="ModeFsr" GroupName="mode" Style="{StaticResource CardOption}">
                  <StackPanel>
                    <WrapPanel><TextBlock Style="{StaticResource Title}" Text="FSR 3 FG" Margin="0,0,8,0"/><Border x:Name="FsrBadge" Style="{StaticResource Badge}" Margin="0,2,0,0" Visibility="Collapsed"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></WrapPanel>
                    <TextBlock Style="{StaticResource Hint}" Text="O gerador de quadros da AMD (FSR). Imagem boa e leve, mas só 2x."/>
                  </StackPanel>
                </RadioButton>
              </UniformGrid>
            </StackPanel>
          </Border>

          <!-- multiplicador e console -->
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="1.3*"/><ColumnDefinition Width="14"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <Border Grid.Column="0" Style="{StaticResource Panel}" Padding="18,16,10,14">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="MULTIPLICADOR"/>
                <StackPanel x:Name="MultPanel" Orientation="Horizontal">
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="2x"><TextBlock Text="2x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="3x"><TextBlock Text="3x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="4x"><StackPanel Orientation="Horizontal"><TextBlock Text="4x" FontWeight="SemiBold" VerticalAlignment="Center"/><Border Style="{StaticResource Badge}" Margin="8,0,0,0"><TextBlock Text="RECOMENDADO" FontSize="9.5" FontWeight="Bold" Foreground="#0B0B0F"/></Border></StackPanel></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="5x"><TextBlock Text="5x" FontWeight="SemiBold"/></RadioButton>
                  <RadioButton GroupName="mult" Style="{StaticResource Pill}" Tag="6x"><TextBlock Text="6x" FontWeight="SemiBold"/></RadioButton>
                </StackPanel>
                <TextBlock x:Name="MultHint" Style="{StaticResource Hint}" Margin="0,10,8,0"/>
              </StackPanel>
            </Border>
            <Border Grid.Column="2" Style="{StaticResource Panel}" Padding="18,16,8,4">
              <StackPanel>
                <TextBlock Style="{StaticResource Section}" Text="CONSOLE"/>
                <UniformGrid Columns="2">
                  <RadioButton x:Name="ConS" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series S"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Mais leve. Recomendado."/>
                    </StackPanel>
                  </RadioButton>
                  <RadioButton x:Name="ConX" GroupName="console" Style="{StaticResource CardOption}">
                    <StackPanel>
                      <TextBlock Style="{StaticResource Title}" Text="Series X"/>
                      <TextBlock Style="{StaticResource Hint}" Text="Gráficos base mais altos, mais pesado."/>
                    </StackPanel>
                  </RadioButton>
                </UniformGrid>
              </StackPanel>
            </Border>
          </Grid>

          <!-- pasta do jogo -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="PASTA DO JOGO"/>
                <TextBlock x:Name="GameDirText" FontSize="13" Foreground="#F2F2F5" TextTrimming="CharacterEllipsis"/>
              </StackPanel>
              <Button x:Name="BtnGameDir" Grid.Column="1" Style="{StaticResource Btn}" Content="Trocar pasta" VerticalAlignment="Center" FontSize="12.5"/>
            </Grid>
          </Border>

          <!-- ETAPA 70: saves (abrir a pasta e importar de outra instalacao) -->
          <Border Style="{StaticResource Panel}" Padding="18,14,14,14">
            <Grid>
              <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
              <StackPanel VerticalAlignment="Center" Margin="0,0,12,0">
                <TextBlock Style="{StaticResource Section}" Margin="0,0,0,4" Text="SAVES"/>
                <TextBlock x:Name="SaveText" FontSize="13" Foreground="#F2F2F5" TextWrapping="Wrap"/>
                <TextBlock Style="{StaticResource Hint}" FontSize="12" Text="Importar traz o save de outra pasta do StivenLVDK, StivenLarp, Larp ou VODKA. O save atual vira backup antes."/>
              </StackPanel>
              <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Center">
                <Button x:Name="BtnSaveOpen" Style="{StaticResource Btn}" Content="Abrir pasta" FontSize="12.5" Margin="0,0,8,0"/>
                <Button x:Name="BtnSaveImport" Style="{StaticResource Btn}" FontSize="12.5"><TextBlock Text="Importar save" FontWeight="SemiBold" Foreground="#FF8CC2"/></Button>
              </StackPanel>
            </Grid>
          </Border>

          <Border Background="#120E12" BorderBrush="#2E1824" BorderThickness="1" CornerRadius="8" Padding="14,10" Margin="0,0,0,6">
            <TextBlock Style="{StaticResource Hint}" Margin="0">
              <Run Text="Dicas:" Foreground="#FF8CC2" FontWeight="Bold"/>
              <Run Text=" o F10 dentro do jogo continua ajustando tudo na hora. Feche Discord e navegador para sobrar RAM. Se algo ficar estranho, use Restaurar padrão com o jogo fechado."/>
            </TextBlock>
          </Border>
        </StackPanel>
      </ScrollViewer>

      <!-- pagina Graficos Avancados (ETAPA 44): as opcoes graficas do F10, montadas pelo codigo a partir de bin\graficos-avancados.txt -->
      <Grid x:Name="PageGraphics" Grid.Row="1" Margin="34,0,22,0" Visibility="Collapsed">
        <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
        <StackPanel Grid.Row="0">
          <TextBlock Text="Gráficos Avançados" FontSize="30" FontWeight="Bold"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,4,0,14" Text="As mesmas opções gráficas do F10, para ajustar antes de abrir o jogo. Cada mudança é salva na hora no settings.ini. Padrão do jogo: deixa o valor que o jogo usaria. Geração de quadros e multiplicador ficam na aba Jogar."/>
          <WrapPanel x:Name="GraphicsTabs" Margin="0,0,0,8"/>
        </StackPanel>
        <ScrollViewer x:Name="GraphicsScroll" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="0,0,0,10">
          <StackPanel x:Name="GraphicsList"/>
        </ScrollViewer>
      </Grid>

      <!-- pagina Sobre -->
      <ScrollViewer x:Name="PageGuide" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Orientações" FontSize="30" FontWeight="Bold" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que ajuda o jogo a rodar liso e sem travadas na nossa build."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="1. ARQUIVO DE PAGINAÇÃO NO DISCO LOCAL C: (O MAIS IMPORTANTE)"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="O jogo usa muita memória. Quando a RAM enche, o Windows usa o arquivo de paginação no lugar dela. Se ele estiver num HD comum ou em outro disco, o jogo congela e engasga."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Altamente recomendado: deixe o arquivo de paginação só no Disco Local C:, de preferência num SSD NVMe, o mesmo do jogo. Deixe uns 40 GB livres no C:."/>
              <TextBlock x:Name="GuidePagefile" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8CC2" Margin="0,2,0,10" TextWrapping="Wrap"/>
              <TextBlock Style="{StaticResource Section}" Margin="0,4,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="2. JOGO E STIVENLVDK NUM SSD"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Deixe a pasta do jogo e a pasta do StivenLVDK num SSD, de preferência NVMe. Num HD comum, o jogo demora muito para carregar e engasga ao andar pela cidade."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="3. PRIMEIRA ABERTURA: ESPERE OS SHADERS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Na primeira vez, e depois de cada atualização, aparece &quot;Compilando pipelines&quot; no topo da tela. Deixe terminar: pode levar vários minutos. Nesse tempo o jogo fica mais lento e com engasgos, e isso é normal."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Depois disso, o jogo abre em poucos segundos. Não apague a pasta cache: é nela que ficam os shaders prontos."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="4. CACHE DE SHADERS DA NVIDIA"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="No Painel de Controle da NVIDIA, em Gerenciar as configurações em 3D, mude &quot;Tamanho do cache do sombreador&quot; para 10 GB ou Ilimitado. Com o padrão, o cache enche e o jogo volta a compilar."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="5. AGENDAMENTO DE GPU ACELERADO POR HARDWARE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue em Configurações do Windows &gt; Sistema &gt; Tela &gt; Gráficos &gt; Alterar configurações gráficas padrão. Reinicie o PC depois. O Frame Generation precisa dele ligado."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="6. DRIVER DE VÍDEO E PROGRAMAS ABERTOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Mantenha o driver da NVIDIA atualizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Com 16 GB de RAM, feche navegador, Discord com vídeo e outros programas pesados antes de jogar: sobra mais memória para o jogo."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="7. DENTRO DO JOGO"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="F10 abre as configurações. Q/E (LB/RB no controle) trocam de aba, as setas mudam a opção na hora e M troca para o menu clássico. F9 mostra o FPS."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Prefira o modo de exibição sem borda. Trocar o modo de exibição com a geração de quadros ligada pode congelar a tela por alguns segundos."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Para mexer no settings.ini à mão, feche o jogo antes."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,12">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="8. CONTROLE"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,6" Text="Ligue o controle antes de abrir o jogo. Com ele ligado, o jogo mostra os botões do controle e esconde o cursor do mouse."/>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageFixes" Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="34,0,12,10" Visibility="Collapsed">
        <ScrollViewer.Resources><Style TargetType="ScrollBar" BasedOn="{StaticResource PinkBar}"/></ScrollViewer.Resources>
        <StackPanel>
          <TextBlock Text="Correções realizadas" FontSize="30" FontWeight="Bold" Margin="0,0,0,6"/>
          <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,18" Text="Tudo o que foi corrigido e melhorado no StivenLVDK até agora, incluindo erros do VODKA e do Larp que a nossa build resolveu."/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="DESEMPENHO E ESTABILIDADE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos engasgos durante o jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Correção oficial da NVIDIA para os blocos que apareciam nas sombras do sol."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos uso de memória RAM: acabou com os congelamentos em PCs com 16 GB."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Shaders compilados em 4 threads: a primeira abertura fica mais rápida."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Núcleo trocado para o VODKA, mais rápido e estável, e atualizado para a versão 0.6.3."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Suporte experimental a placas AMD: o launcher detecta a placa e abre o núcleo do Larp nas AMD e o VODKA nas NVIDIA."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Abertura em uns 10 segundos depois da primeira vez (VODKA 0.5.5)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Mais pipelines preparados no carregamento, para reduzir travadas em cutscenes e áreas movimentadas (VODKA 0.6.0). Quanto mais RAM livre, melhor."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidas a franja colorida na beira da água e geometrias inválidas no ray tracing (VODKA 0.6.0)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigidos os blocos brancos e rosa na fumaça das boates (VODKA 0.6.1)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Menos travadas ao mirar, dar zoom e em tiroteios (VODKA 0.6.1 e 0.6.2)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O menu inicial responde enquanto os pipelines compilam (VODKA 0.6.3)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a fumaça e as explosões vermelhas/laranja à noite e em lugares fechados."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o chuviscado que aparecia no DLSS Ray Reconstruction."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Novas resoluções 16:10 (1920x1200, 2560x1600 e outras)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS padrão em Balanceado: melhor equilíbrio entre imagem e FPS."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="GERAÇÃO DE QUADROS"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="MFG Super Motion: o DLSS Frame Generation liberado nas RTX 2000 e 3000."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Geração de quadros liberada até 6x (o VODKA oficial vai até 4x)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Estilo &quot;Fluidez alta, imagem mais limpa&quot; (modelo completo) como padrão recomendado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="DLSS FG nativo para RTX 40 e 50, sem mods. Nas RTX 50, já vem marcado e vai até 6x."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O 6x não cai mais para 4x quando o Frame Generation é religado (depois de um Alt+Tab, por exemplo)."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="MENU F10 E PAINEL F9"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10, painel F9 e aviso de compilação traduzidos para português, com 25 opções que faltavam."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="F10 com visual novo (o do Larp): abas no topo e a explicação de cada opção ao lado. A tecla M volta para o menu clássico."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o travamento ao mexer nas opções do F10 com as setas."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Setas mudam a opção na hora; LB/RB (ou Q/E) trocam de aba."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigido o jogo sem controle depois de fechar o F10 (precisava clicar para voltar a jogar)."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="O rodapé do F10 mostra os botões do controle quando ele está ligado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Painel F9 com o FPS da geração de quadros em destaque e o FPS base do jogo ao lado."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CONTROLE E MOUSE"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Um analógico com drift leve não trava mais o controle nem troca os ícones da tela para o teclado."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Com o controle ligado, os ícones do jogo ficam sempre os do controle."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Cursor do Windows escondido no jogo, no mapa e nos menus quando o controle está em uso."/></Grid>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,10">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="LAUNCHER"/>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Launcher próprio do StivenLVDK, em preto e rosa, com a escolha da pasta do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Gráficos Avançados: mais de 100 opções gráficas em abas por categoria, para ajustar fora do jogo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso quando sai uma versão nova, e pacote de atualização para quem já tem a build."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Importar save acha sozinho os saves do Larp, do LarpCity e do VODKA, e faz backup do atual antes."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Corrigida a confirmação do Importar save, que dizia 0 jogos salvos mesmo quando havia save."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Aviso do Agendamento de GPU acelerado por hardware, sem o falso &quot;desligado&quot;."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="&quot;Restaurar padrão&quot; volta tudo ao padrão do StivenLVDK, inclusive o menu F10 novo."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="Título da janela do jogo com o nome StivenLVDK."/></Grid>
              <Grid Margin="0,0,0,6"><Grid.ColumnDefinitions><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions><TextBlock Text="&#x2714;" Foreground="#FF2E88" FontSize="11" Margin="0,2,0,0"/><TextBlock Grid.Column="1" Style="{StaticResource Hint}" FontSize="13.5" TextWrapping="Wrap" Text="AMD (experimental): F9, F10 e aviso de compilação com o mesmo visual preto e rosa da versão NVIDIA."/></Grid>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
      <ScrollViewer x:Name="PageAbout" Grid.Row="1" VerticalScrollBarVisibility="Hidden" Padding="34,0,30,10" Visibility="Collapsed">
        <StackPanel>
          <TextBlock Text="Sobre e créditos" FontSize="30" FontWeight="Bold" Margin="0,0,0,20"/>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="O QUE É O STIVENLVDK"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Text="O StivenLVDK é uma build feita com as melhores features do Larp e do VODKA: tudo de melhor unido em uma coisa só, e otimizado."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,8,0,0" Text="Tudo traduzido para português, com a geração de quadros (MFG Super Motion) liberada em até 6x para as placas de vídeo RTX das séries 2000 e 3000."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="QUEM FEZ"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5"><Run Text="Build feita por "/><Run Text="Stiven Melo" Foreground="#FF8CC2" FontWeight="Bold"/><Run Text=", um grande fã da franquia Grand Theft Auto desde 2006."/></TextBlock>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="CRÉDITOS"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="Larp (LarpCity), o projeto original, base das features e núcleo para AMD, GPL-3.0: "/><Hyperlink NavigateUri="https://github.com/larpcity/larp" Foreground="#FF8CC2">github.com/larpcity/larp</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8"><Run Text="VODKA, por skuza, GPL-3.0 (o núcleo para NVIDIA, aqui recompilado com 6x e em português): "/><Hyperlink NavigateUri="https://github.com/skuza-oss/vodka" Foreground="#FF8CC2">github.com/skuza-oss/vodka</Hyperlink></TextBlock>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Margin="0,0,0,8" Text="MFG Super Motion (dlssg_sm86), por sdli1995, MIT."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13" Text="NVIDIA Streamline e DLSS."/>
            </StackPanel>
          </Border>
          <Border Style="{StaticResource Panel}" Padding="18,16,18,16">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Text="STIVENLVDK NO GITHUB"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13"><Hyperlink NavigateUri="https://github.com/Stiven0101/StivenLVDK" Foreground="#FF8CC2">github.com/Stiven0101/StivenLVDK</Hyperlink></TextBlock>
            </StackPanel>
          </Border>
        </StackPanel>
      </ScrollViewer>
    </Grid>

    <!-- barra de acao -->
    <Border Grid.Row="1" Grid.ColumnSpan="2" Background="{StaticResource Elev}" BorderBrush="{StaticResource Line}" BorderThickness="0,1,0,0" Padding="20,12,20,12">
      <Grid>
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
          <Ellipse Width="8" Height="8" Fill="#FF2E88" Margin="0,0,10,0" VerticalAlignment="Center"/>
          <TextBlock x:Name="Status" Style="{StaticResource Hint}" Margin="0" Text="Pronto para jogar." VerticalAlignment="Center" MaxWidth="460"/>
        </StackPanel>
        <Button x:Name="BtnRestore" Grid.Column="1" Style="{StaticResource Btn}" Content="Restaurar padrão" Margin="0,0,10,0"/>
        <Button x:Name="BtnFolder" Grid.Column="2" Style="{StaticResource Btn}" Content="Abrir pasta" Margin="0,0,14,0"/>
        <Button x:Name="BtnPlay" Grid.Column="3" Cursor="Hand">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border x:Name="b" CornerRadius="8" Padding="40,12" Background="#FF2E88">
                <StackPanel Orientation="Horizontal">
                  <TextBlock Text="&#x25B6;" FontSize="14" Foreground="#0B0B0F" VerticalAlignment="Center" Margin="0,0,10,0"/>
                  <TextBlock Text="JOGAR" FontSize="17" FontWeight="Black" Foreground="#0B0B0F"/>
                </StackPanel>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#FF5AA0"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
      </Grid>
    </Border>

    <!-- primeira vez: escolher a pasta do jogo -->
    <Border x:Name="Welcome" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F20B0B0F" Visibility="Collapsed">
      <Border Background="#15151C" BorderBrush="#FF2E88" BorderThickness="1" CornerRadius="14"
              Width="560" Padding="34,30" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <Image x:Name="WelcomeLogo" Height="160" HorizontalAlignment="Center" Margin="0,-6,0,10" RenderOptions.BitmapScalingMode="HighQuality"/>
          <TextBlock FontSize="34" FontWeight="Black" HorizontalAlignment="Center">
            <Run Text="Bem-vindo ao " Foreground="#F2F2F5"/><Run Text="Stiven" Foreground="#F2F2F5"/><Run Text="LVDK" Foreground="#FF2E88"/>
          </TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,14,0,0"
                     Text="Para começar, escolha a pasta raiz do jogo: a pasta que tem o arquivo game_scarlett_master.exe."/>
          <TextBlock Style="{StaticResource Hint}" TextAlignment="Center" Margin="0,8,0,0"
                     Text="Isso só é pedido uma vez. Depois é só escolher como jogar e clicar em JOGAR."/>
          <Button x:Name="BtnWelcome" Style="{StaticResource Btn}" Margin="0,24,0,0" HorizontalAlignment="Center" FontSize="15">
            <TextBlock Text="Escolher pasta do jogo" FontWeight="SemiBold" Foreground="#FF8CC2"/>
          </Button>
          <TextBlock x:Name="WelcomeStatus" Style="{StaticResource Hint}" TextAlignment="Center" Foreground="#FF6B6B" Margin="0,12,0,0"/>
          <Button x:Name="BtnWelcomeClose" Style="{StaticResource Btn}" Margin="0,18,0,0" HorizontalAlignment="Center" Content="Fechar"/>
        </StackPanel>
      </Border>
    </Border>
    <!-- primeira vez: orientacao do arquivo de paginacao (ETAPA 66) -->
    <Border x:Name="Guide" Grid.RowSpan="2" Grid.ColumnSpan="2" Background="#F20B0B0F" Visibility="Collapsed">
      <Border Background="#15151C" BorderBrush="#FF2E88" BorderThickness="1" CornerRadius="14" Width="640" Padding="32,26" HorizontalAlignment="Center" VerticalAlignment="Center">
        <StackPanel>
          <TextBlock FontSize="26" FontWeight="Black" HorizontalAlignment="Center"><Run Text="Antes de jogar" Foreground="#F2F2F5"/></TextBlock>
          <TextBlock Style="{StaticResource Hint}" FontSize="14" TextAlignment="Center" Margin="0,10,0,14" TextWrapping="Wrap" Text="É altamente recomendado deixar o arquivo de paginação do Windows no Disco Local C:, de preferência num SSD NVMe, junto com o jogo. Sem isso o jogo pode congelar e engasgar quando a memória RAM enche."/>
          <TextBlock x:Name="GuidePagefilePop" Style="{StaticResource Hint}" FontSize="13.5" Foreground="#FF8CC2" TextAlignment="Center" Margin="0,0,0,14" TextWrapping="Wrap"/>
          <Border Background="#100D11" BorderBrush="#2E1824" BorderThickness="1" CornerRadius="8" Padding="16,12,16,8">
            <StackPanel>
              <TextBlock Style="{StaticResource Section}" Margin="0,0,0,8" Text="COMO TROCAR"/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="1.  Aperte Win + R, digite sysdm.cpl e aperte Enter."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="2.  Na aba Avançado, em Desempenho, clique em Configurações."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="3.  De novo na aba Avançado, em Memória virtual, clique em Alterar."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="4.  Desmarque &quot;Gerenciar automaticamente o tamanho do arquivo de paginação de todas as unidades&quot;."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="5.  Clique na unidade C:, marque &quot;Tamanho gerenciado pelo sistema&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="6.  Clique em cada outra unidade (D:, E:...), marque &quot;Sem arquivo de paginação&quot; e clique em Definir."/>
              <TextBlock Style="{StaticResource Hint}" FontSize="13.5" Margin="0,0,0,4" Text="7.  Clique em OK em todas as janelas e reinicie o PC."/>
            </StackPanel>
          </Border>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,20,0,0">
            <Button x:Name="BtnGuideAll" Style="{StaticResource Btn}" Margin="0,0,10,0" Content="Ver todas as orientações"/>
            <Button x:Name="BtnGuideOk" Style="{StaticResource Btn}"><TextBlock Text="Entendi" FontWeight="SemiBold" Foreground="#FF8CC2"/></Button>
          </StackPanel>
          <TextBlock Style="{StaticResource Hint}" FontSize="12" TextAlignment="Center" Margin="0,12,0,0" Text="Esta janela só aparece uma vez. As orientações ficam na aba Orientações, no menu ao lado."/>
        </StackPanel>
      </Border>
    </Border>

  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
'ModeDlss','ModeNative','NativeHint','ModeMvfg','ModeFsr','PresetBox','PresetC','PresetA','MultPanel','MultHint','ConS','ConX',
'BtnRestore','BtnFolder','BtnPlay','Status','UpdateBox','GameDirText','BtnGameDir','Welcome','BtnWelcome','WelcomeStatus' |
    ForEach-Object { $ui[$_] = $win.FindName($_) }
# ETAPA 40: janela sem a moldura do Windows (como o launcher do VODKA): arrastar, minimizar, fechar e as paginas.
$win.FindName('TitleBar').Add_MouseLeftButtonDown({ try { $win.DragMove() } catch {} })
$win.FindName('BtnMin').Add_Click({ $win.WindowState = 'Minimized' })
$win.FindName('BtnClose').Add_Click({ $win.Close() })
$win.FindName('BtnWelcomeClose').Add_Click({ $win.Close() })
function Show-Page([string]$name) {
    foreach ($p in 'PagePlay', 'PageGraphics', 'PageFixes', 'PageAbout', 'PageGuide') { $win.FindName($p).Visibility = $(if ($p -eq $name) { 'Visible' } else { 'Collapsed' }) }
}
$win.FindName('NavPlay').Add_Checked({ Show-Page 'PagePlay' })
$win.FindName('NavGraphics').Add_Checked({ Show-Page 'PageGraphics'; Update-GraphicsPage })
$win.FindName('NavFixes').Add_Checked({ Show-Page 'PageFixes' })
$win.FindName('NavAbout').Add_Checked({ Show-Page 'PageAbout' })
$win.FindName('NavGuide').Add_Checked({ Show-Page 'PageGuide' })

# logo e icone (bin\assets). Sem os arquivos, o launcher abre igual, so sem a imagem.
function Read-Image([string]$path) {
    if (-not (Test-Path $path)) { return $null }
    $b = New-Object Windows.Media.Imaging.BitmapImage
    $b.BeginInit(); $b.CacheOption = 'OnLoad'; $b.UriSource = [Uri]$path; $b.EndInit(); $b.Freeze(); $b
}
$logoImg = Read-Image (Join-Path $bin 'assets\logo.png')
if ($logoImg) { $win.FindName('LogoImg').Source = $logoImg; $win.FindName('WelcomeLogo').Source = $logoImg }
$win.AddHandler([Windows.Documents.Hyperlink]::RequestNavigateEvent, [Windows.Navigation.RequestNavigateEventHandler]{ param($s, $e) Start-Process $e.Uri.AbsoluteUri; $e.Handled = $true })
$iconFile = Join-Path $bin 'assets\icon.ico'
if (Test-Path $iconFile) { try { $win.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$iconFile) } catch {} }

# --- pasta do jogo (game-dir.txt, o mesmo arquivo que o configure.cmd escreve) ---
$gameDirFile = Join-Path $here 'game-dir.txt'
$gameExe = 'game_scarlett_master.exe'
function Get-GameDir {
    if (-not (Test-Path $gameDirFile)) { return $null }
    $d = (Get-Content $gameDirFile -TotalCount 1 -Encoding UTF8).Trim()
    if ($d -and (Test-Path (Join-Path $d $gameExe))) { $d } else { $null }
}
function Show-GameDir {
    $d = Get-GameDir
    if ($d) {
        $ui.GameDirText.Text = $d; $ui.GameDirText.ToolTip = $d
        $ui.Welcome.Visibility = 'Collapsed'; $ui.BtnPlay.IsEnabled = $true
    } else {
        $ui.GameDirText.Text = 'nenhuma pasta escolhida'
        $ui.Welcome.Visibility = 'Visible'; $ui.BtnPlay.IsEnabled = $false
    }
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
    $dlg.Description = "Escolha a pasta raiz do jogo (a que tem o $gameExe)"
    $dlg.ShowNewFolderButton = $false
    $cur = Get-GameDir; if ($cur) { $dlg.SelectedPath = $cur }
    if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return $null }
    $pick = $dlg.SelectedPath
    if (Test-Path (Join-Path $pick $gameExe)) { return $pick }
    # aceita tambem a pasta logo acima, se so uma subpasta tiver o jogo
    $sub = @(Get-ChildItem $pick -Directory -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.FullName $gameExe) })
    if ($sub.Count -eq 1) { return $sub[0].FullName }
    throw "Não achei o $gameExe em $pick. Escolha a pasta que tem esse arquivo."
}
function Invoke-GameDirPick([System.Windows.Controls.TextBlock]$msg) {
    try {
        $d = Select-GameDir
        if (-not $d) { return }
        $d = (Resolve-Path $d).Path
        Set-Content -Path $gameDirFile -Value $d -Encoding UTF8
        $msg.Text = ''; $ui.Status.Text = 'Pasta do jogo salva.'
        Show-GameDir
    } catch { $msg.Text = $_.Exception.Message }
}
$ui.BtnWelcome.Add_Click({ Invoke-GameDirPick $ui.WelcomeStatus })
$ui.BtnGameDir.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de trocar a pasta.'; return }
    Invoke-GameDirPick $ui.Status
})
$multButtons = @($ui.MultPanel.Children)

# placa de video: o DLSS FG nativo precisa de RTX 40/50; o MFG Super Motion, de NVIDIA (feito para RTX 20/30)
# ETAPA 81: o fabricante vem do codigo do hardware (bin\placa.ps1), o mesmo que o launch.ps1 usa
. (Join-Path $bin 'placa.ps1')
$gpuList = @(Get-GpuList)
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_GPU) {   # so para conferir o visual
    $gpuList = @($env:STIVENLARP_LAUNCHER_FAKE_GPU -split ' / ' | ForEach-Object { [pscustomobject]@{ Name = $_; Id = 'PCI\VEN_' + $(if ($_ -match 'NVIDIA') { '10DE' } elseif ($_ -match 'AMD|Radeon') { '1002' } else { '8086' }) } })
}
$gpuPick = Select-Gpu $gpuList
$gpu = @{
    Name   = $gpuPick.Name
    Nvidia = $gpuPick.Vendor -eq 'nvidia'
    Amd    = $gpuPick.Vendor -eq 'amd'
    Rtx50  = $gpuPick.Name -match 'GeForce RTX\s*50[5-9]0'   # ETAPA 89: so as GeForce (Quadro RTX 5000 e RTX 5000 Ada nao sao serie 50)
    Rtx40  = $gpuPick.Name -match 'RTX\s*40\d\d'
    Gtx    = $gpuPick.Vendor -eq 'nvidia' -and $gpuPick.Name -match '\bGTX\b'   # ETAPA 91: sem DLSS
}
if (-not ($gpu.Rtx40 -or $gpu.Rtx50)) {
    $ui.ModeNative.IsEnabled = $false
    $ui.NativeHint.Text = "Para RTX 40/50, é a melhor opção possível: o Frame Generation nativo da placa, sem mods. Sua placa: $($gpu.Name)."
}
# ETAPA 89: serie 50 -> o DLSS FG nativo vem primeiro, recomendado e marcado. Vai ate 6x com o driver 595.97 ou mais novo
# (DLSS 4.5). Com driver antigo o nucleo baixa sozinho para o que a placa aceitar (4x).
$gpu.Driver = 0
if ($gpu.Rtx50) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('NativeBadge').Visibility = 'Visible'
    $title = $win.FindName('OtherGenTitle'); $grid = $win.FindName('OtherGenGrid'); $box = $ui.ModeDlss.Parent
    $box.Children.Remove($title); $box.Children.Remove($grid)
    $at = $box.Children.IndexOf($ui.ModeDlss)
    $box.Children.Insert($at, $grid); $box.Children.Insert($at + 1, $title)
    $title.Margin = '0,12,0,8'
    $ui.NativeHint.Text = 'O Frame Generation da sua RTX 50, sem mods. A melhor opção para a sua placa, de 2x a 6x.'
    try {
        # "32.0.15.9597" -> 595.97
        $dv = [string](Get-CimInstance Win32_VideoController -ErrorAction Stop | Where-Object { $_.PNPDeviceID -like 'PCI\VEN_10DE*' } | Select-Object -First 1).DriverVersion
        if ($env:STIVENLARP_LAUNCHER_SNAPSHOT -and $env:STIVENLARP_LAUNCHER_FAKE_DRIVER) { $dv = $env:STIVENLARP_LAUNCHER_FAKE_DRIVER }   # so para conferir o visual
        $n = $dv -replace '\D', ''
        if ($n.Length -ge 5) { $gpu.Driver = [int]$n.Substring($n.Length - 5) }
    } catch { }
}
# ETAPA 91: GTX nao tem DLSS -> o FSR 3 FG (2x) vem recomendado e marcado. O Super Motion continua clicavel para quem quiser testar.
if ($gpu.Gtx) {
    $win.FindName('DlssBadge').Visibility = 'Collapsed'
    $win.FindName('FsrBadge').Visibility = 'Visible'
    $win.FindName('GpuWarnTitle').Text = 'Placa GTX: sem suporte oficial'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O StivenLVDK é feito para RTX, e o DLSS não existe nas GTX. Para tentar, use o FSR 3 FG, Series S e 1280x720. Há relatos de FPS baixo, interiores muito escuros e, em algumas GTX, jogo quase sem imagem."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
}
if (-not $gpu.Nvidia) {
    $ui.ModeDlss.IsEnabled = $false
    $ui.ModeDlss.ToolTip = "O MFG Super Motion usa o DLSS da NVIDIA. Sua placa: $($gpu.Name)."
}
# ETAPA 74: o VODKA so da suporte a NVIDIA. Se o Windows nao disser o nome da placa, nao avisa.
$gpuUnsupported = [bool]$gpu.Name -and -not $gpu.Nvidia -and -not $gpu.Amd
# ETAPA 80: placa AMD abre o nucleo do Larp (bin\larp-amd\larp.exe) em vez do VODKA. Geradores: MVFG (ate 6x) e FSR (2x).
if ($gpu.Amd) {
    $win.FindName('GpuWarnTitle').Text = 'Placa AMD: o jogo abre com o núcleo do Larp (em teste)'
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O VODKA só funciona em NVIDIA, então o launcher usa o Larp, que tem suporte a AMD. Os saves são os mesmos. Algumas placas AMD ainda podem ter crashes."
    $win.FindName('GpuWarnMore').Visibility = 'Collapsed'
    $win.FindName('GpuWarn').Visibility = 'Visible'
    foreach ($n in 'ModeDlss', 'PresetBox', 'OtherGenTitle', 'ModeNative') { $win.FindName($n).Visibility = 'Collapsed' }
    $ui.ModeMvfg.Visibility = 'Visible'
    $win.FindName("PlayHint").Text = "Escolha como jogar e clique em JOGAR. O F10 dentro do jogo ajusta o resto na hora."
}
if ($gpuUnsupported) {
    $win.FindName('GpuWarnText').Text = "Sua placa: $($gpu.Name). O StivenLVDK é para NVIDIA RTX e, em teste, AMD. Em outras placas o jogo costuma fechar sozinho ao compilar os shaders, com qualquer gerador de quadros."
    $win.FindName('GpuWarn').Visibility = 'Visible'
}

function Get-Mode { if ($ui.ModeDlss.IsChecked) { 'dlss' } elseif ($ui.ModeNative.IsChecked) { 'native' } elseif ($ui.ModeFsr.IsChecked) { 'fsr' } else { 'mvfg' } }
function Get-Mult { ($multButtons | Where-Object { $_.IsChecked } | Select-Object -First 1).Tag }

function Update-Ui {
    $mode = Get-Mode
    $ui.PresetBox.IsEnabled = ($mode -eq 'dlss')
    $ui.PresetBox.Opacity = if ($mode -eq 'dlss') { 1 } else { 0.4 }
    foreach ($b in $multButtons) {
        $only2x = ($mode -eq 'fsr') -or ($mode -eq 'native' -and -not $gpu.Rtx50)
        $b.IsEnabled = (-not $only2x -or $b.Tag -eq '2x')
        if ($only2x -and $b.Tag -eq '2x') { $b.IsChecked = $true }
        # 5x e 6x: MFG Super Motion, MVFG na AMD e, desde a ETAPA 89, o DLSS FG nativo da RTX 50
        if ($mode -ne 'dlss' -and -not ($gpu.Rtx50 -and $mode -eq 'native') -and -not ($gpu.Amd -and $mode -eq 'mvfg') -and ($b.Tag -eq '5x' -or $b.Tag -eq '6x')) {
            $b.IsEnabled = $false
            if ($b.IsChecked) { ($multButtons | Where-Object { $_.Tag -eq $(if ($only2x) { '2x' } else { '4x' }) }).IsChecked = $true }
        }
    }
    $ui.MultHint.Text = switch ($mode) {
        'fsr'  { 'O FSR gera só 1 quadro a cada quadro do jogo: fica em 2x.' }
        'native' { if ($gpu.Rtx50 -and $gpu.Driver -gt 0 -and $gpu.Driver -lt 59597) { "5x e 6x precisam do driver NVIDIA 595.97 ou mais novo. O seu é o $([int][math]::Floor($gpu.Driver / 100)).$('{0:00}' -f ($gpu.Driver % 100)): o jogo fica em até 4x." } elseif ($gpu.Rtx50) { 'RTX 50: de 2x a 6x. Quanto menos, mais limpa a imagem gerada e menor a latência.' } else { 'RTX 40: o DLSS FG nativo gera 1 quadro por quadro (2x).' } }
        'dlss' { 'Até 6x no MFG Super Motion. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
        default { 'Até 6x no MVFG. Quanto menos, mais limpa a imagem gerada e menor a latência.' }
    }
}

# estado inicial
# ETAPA 89: na serie 50 o padrao e o nativo. Quem ja tinha escolhido antes passa uma vez; depois vale a escolha da pessoa.
if ($gpu.Rtx50 -and -not $state.rtx50_native) { $state.mode = 'native'; $state.rtx50_native = $true }
# ETAPA 91: nas GTX, o FSR; tambem passa uma vez so
if ($gpu.Gtx -and -not $state.gtx_fsr) { $state.mode = 'fsr'; $state.gtx_fsr = $true }
switch ($state.mode) { 'mvfg' { $ui.ModeDlss.IsChecked = $true } 'fsr' { $ui.ModeFsr.IsChecked = $true } 'native' { $ui.ModeNative.IsChecked = $true } default { $ui.ModeDlss.IsChecked = $true } }
if (-not $ui.ModeNative.IsEnabled -and $ui.ModeNative.IsChecked) { $ui.ModeDlss.IsChecked = $true }
if (-not $ui.ModeDlss.IsEnabled -and $ui.ModeDlss.IsChecked) { if ($gpu.Amd) { $ui.ModeMvfg.IsChecked = $true } else { $ui.ModeFsr.IsChecked = $true } }
if ($state.preset -eq 'A') { $ui.PresetA.IsChecked = $true } else { $ui.PresetC.IsChecked = $true }
if ($state.console -eq 'X') { $ui.ConX.IsChecked = $true } else { $ui.ConS.IsChecked = $true }
($multButtons | Where-Object { $_.Tag -eq $state.mult } | Select-Object -First 1 | ForEach-Object { $_.IsChecked = $true })
if (-not (Get-Mult)) { $multButtons[2].IsChecked = $true }   # 4x, o recomendado
foreach ($r in @($ui.ModeDlss, $ui.ModeNative, $ui.ModeMvfg, $ui.ModeFsr)) { $r.Add_Checked({ Update-Ui }) }
Update-Ui
Show-GameDir
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'fixes') { $win.FindName('NavFixes').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'about') { $win.FindName('NavAbout').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_FORCE_WELCOME) { $ui.Welcome.Visibility = 'Visible' }   # so para conferir o visual

# ETAPA 66: orientacao do arquivo de paginacao. A janela so aparece na primeira vez; depois fica na aba Orientacoes.
function Get-PagefileText {
    try {
        $use = @(Get-CimInstance Win32_PageFileUsage -ErrorAction Stop | ForEach-Object { $_.Name.Substring(0, 2).ToUpper() } | Sort-Object -Unique)
        if ($use.Count -eq 0) { return 'No seu PC: o arquivo de paginação está desligado. Ligue no C: seguindo os passos abaixo.' }
        $drv = $use -join ', '
        if ($use.Count -eq 1 -and $use[0] -eq 'C:') { return 'No seu PC: o arquivo de paginação já está só no C:. Tudo certo.' }
        if ($use -contains 'C:') { return "No seu PC: o arquivo de paginação está em $drv. O ideal é deixar só no C:." }
        return "No seu PC: o arquivo de paginação está em $drv, fora do C:. Recomendado trocar seguindo os passos abaixo."
    } catch { return '' }
}
$pfText = Get-PagefileText
$win.FindName('GuidePagefile').Text = $pfText; $win.FindName('GuidePagefilePop').Text = $pfText
$guide = $win.FindName('Guide')
if (-not $state.guide_seen) { $guide.Visibility = 'Visible' }
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) { $guide.Visibility = $(if ($env:STIVENLARP_LAUNCHER_FORCE_GUIDE) { 'Visible' } else { 'Collapsed' }) }   # so para conferir o visual
$hideGuide = {
    $guide.Visibility = 'Collapsed'
    if (-not $state.guide_seen) { $state.guide_seen = $true; try { $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8 } catch {} }
}
$win.FindName('BtnGuideOk').Add_Click({ & $hideGuide })
$win.FindName('BtnGuideAll').Add_Click({ & $hideGuide; $win.FindName('NavGuide').IsChecked = $true })

if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'guide') { $win.FindName('NavGuide').IsChecked = $true }   # so para conferir o visual

function Set-IniValue([string]$path, [string]$key, [string]$value, [string]$sep) {
    $text = [IO.File]::ReadAllText($path)
    $pattern = '(?m)^' + [regex]::Escape($key) + '\s*=[^\r\n]*'
    if (-not [regex]::IsMatch($text, $pattern)) { throw "$key não encontrado em $path" }
    $text = [regex]::Replace($text, $pattern, "$key$sep$value")
    [IO.File]::WriteAllText($path, $text)
}

function Test-GameOpen { [bool](Get-Process vodka, larp -ErrorAction SilentlyContinue) }

# --- ETAPA 44: pagina Graficos Avancados ---
# bin\graficos-avancados.txt: secao|chave|nome|valor1;valor2;...|descricao (tirado do codigo do VODKA).
# Grava no data\7952987A\settings.ini a chave da secao certa; a que nao existir e acrescentada no fim da secao.
$graphicsFile = Join-Path $bin 'graficos-avancados.txt'
$valueNames = @{ 'default' = 'padrão do jogo'; 'off' = 'desligado'; 'on' = 'ligado'; 'native' = 'nativo'; 'quality' = 'qualidade'
    'balanced' = 'equilibrado'; 'performance' = 'desempenho'; 'ultra performance' = 'ultra desempenho'; 'ultra quality' = 'ultra qualidade'
    'low' = 'baixo'; 'medium' = 'médio'; 'high' = 'alto'; 'ultra' = 'ultra'; 'full' = 'completo'; 'borderless' = 'sem bordas'
    'windowed' = 'janela'; '1 level down' = '1 nível abaixo'; '2 levels down' = '2 níveis abaixo'; 'dlss' = 'DLSS'; 'fsr' = 'FSR'
    'xess' = 'XeSS'; 'rcas' = 'RCAS'; 'cas' = 'CAS'; 'boost' = 'boost' }
# ETAPA 80: opcoes que so o VODKA tem (nao aparecem com placa AMD, que usa o Larp)
$vodkaOnly = 'aim_vignette', 'crowd_density', 'dark_edges', 'depth_of_field', 'display_mode', 'draw_scale', 'heat_haze', 'ray_reconstruction', 'traffic_density', 'upscaler_sharpener'
function Get-ValueName([string]$v) { if ($valueNames.ContainsKey($v)) { $valueNames[$v] } else { $v } }

function Read-IniValues([string]$path) {
    $out = @{}; $sec = ''
    if (-not (Test-Path $path)) { return $out }
    foreach ($line in [IO.File]::ReadAllLines($path)) {
        if ($line -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); continue }
        if ($line -match '^\s*([A-Za-z0-9_]+)\s*=\s*(.*?)\s*$') { $out["$sec|$($Matches[1])"] = $Matches[2] }
    }
    $out
}

function Set-IniKey([string]$path, [string]$section, [string]$key, [string]$value) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $path) { [IO.File]::ReadAllLines($path) | ForEach-Object { $lines.Add($_) } }
    $sec = ''; $secEnd = -1; $found = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match '^\s*\[([^\]]+)\]') { $sec = $Matches[1].Trim(); if ($sec -eq $section) { $secEnd = $i }; continue }
        if ($sec -eq $section) {
            if ($lines[$i] -match ('^\s*' + [regex]::Escape($key) + '\s*=')) { $lines[$i] = "$key = $value"; $found = $true; break }
            if ($lines[$i].Trim()) { $secEnd = $i }
        }
    }
    if (-not $found) {
        if ($secEnd -lt 0) { $lines.Add(''); $lines.Add("[$section]"); $lines.Add(''); $lines.Add("$key = $value") }
        else { $lines.Insert($secEnd + 1, ''); $lines.Insert($secEnd + 2, "$key = $value") }
    }
    [IO.File]::WriteAllText($path, (($lines -join "`r`n") + "`r`n"))
}

# ETAPA 45: cada opcao numa categoria (a ordem da lista e a ordem na tela)
$graphicsCategories = @(
    @('video',  'VÍDEO E TELA',              'Resolução, janela, HDR e limite de FPS.', 'Vídeo e tela'),
    @('upscale','UPSCALE E NITIDEZ',         'DLSS/FSR, modo do upscaler, nitidez e anti-aliasing.', 'Upscale e nitidez'),
    @('perf',   'DESEMPENHO E LATÊNCIA',     'Reflex, memória de vídeo, distância de desenho e densidade.', 'Desempenho e latência'),
    @('camera', 'CÂMERA E EFEITOS DE TELA',  'Primeira pessoa, desfoques, vinhetas e lens flare.', 'Câmera e efeitos'),
    @('light',  'ILUMINAÇÃO',                'Iluminação global, volumétricos e oclusão.', 'Iluminação'),
    @('shadow', 'SOMBRAS',                   'Sombras do sol, das luzes e da vegetação.', 'Sombras'),
    @('rt',     'RAY TRACING',               'Sombras com ray tracing e a estrutura RT.', 'Ray tracing'),
    @('texture','TEXTURAS',                  'Qualidade e distância das texturas.', 'Texturas'),
    @('detail', 'DETALHES E DISTÂNCIA',      'Objetos, vegetação, veículos e superfícies.', 'Detalhes e distância'),
    @('water',  'REFLEXOS E ÁGUA',           'Espelhos, reflexos e a água.', 'Reflexos e água'),
    @('people', 'PERSONAGENS E PARTÍCULAS',  'Pelo, cabelo e partículas.', 'Personagens e partículas'),
    @('other',  'OUTROS',                    '', 'Outros')
)
function Get-GraphicsCategory([string]$k) {
    switch -regex ($k) {
        '^(resolution|display_mode|hdr|frame_rate|sync_interval|desired_fps|gamma)$' { return 'video' }
        '^(upscaler.*|ray_reconstruction|scaling_mode|taa|sharpen_intensity|manual_mip_bias|map_msaa)$' { return 'upscale' }
        '^(reflex|texture_detail|draw_scale|crowd_density|traffic_density|async_compute_enabled|transfer_queues_enabled|vrs_enabled|graphics_quality_preset)$' { return 'perf' }
        '^(first_person|depth_of_field|vignette|aim_vignette|dark_edges|heat_haze|motion_blur.*|lens_flares.*)$' { return 'camera' }
        '^(rt_.*|bvh_quality)$' { return 'rt' }
        'shadow' { return 'shadow' }
        '^(global_illumination_quality|lighting_quality|volumetrics.*|subsurface_scatter_quality|alpha_transmission|timecycle_quality|ssro_sample_count)$' { return 'light' }
        '^(water_.*|mirror_quality|reflection_quality)$' { return 'water' }
        '^(texture_.*|tex_lod_.*|decoration_resolution_shift|max_tex_upgrades_per_frame|.*_max_texture_quality)$' { return 'texture' }
        '^(particle_quality|fur_display_quality|hair_.*)$' { return 'people' }
        '^(lod_scale|grass_lod|small_cull_threshold|tessellation|tree_.*|imposter_quality|vehicle_.*|pom_quality|decal_quality|deepsurface_quality|damage_models_enabled)$' { return 'detail' }
        default { return 'other' }
    }
}

$script:graphicsBuilt = $false
$script:graphicsTab = 'video'
function Update-GraphicsPage {
    # ETAPA 46: abas horizontais por categoria; a lista mostra so a aba escolhida
    $tabs = $win.FindName('GraphicsTabs')
    if (-not $script:graphicsBuilt) {
        $tabs.Children.Clear()
        foreach ($cat in $graphicsCategories) {
            if ($cat[0] -eq 'other') { continue }
            $rb = New-Object Windows.Controls.RadioButton -Property @{ GroupName = 'gtab'; Style = $win.FindResource('Pill'); Tag = $cat[0]; Margin = '0,0,8,8' }
            $rb.Content = New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[3]; FontWeight = 'SemiBold'; FontSize = 13 }
            if ($cat[0] -eq $script:graphicsTab) { $rb.IsChecked = $true }
            $rb.Add_Checked({ param($s, $e) $script:graphicsTab = $s.Tag; Update-GraphicsPage })
            $tabs.Children.Add($rb) | Out-Null
        }
        $script:graphicsBuilt = $true
    }
    $list = $win.FindName('GraphicsList'); $list.Children.Clear()
    $win.FindName('GraphicsScroll').ScrollToTop()
    if (-not (Test-Path $graphicsFile)) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = 'Falta o bin\graficos-avancados.txt.'; Foreground = '#FF6B6B' })) | Out-Null; return }
    $values = Read-IniValues $settingsIni
    $cat = $graphicsCategories | Where-Object { $_[0] -eq $script:graphicsTab } | Select-Object -First 1
    if ($cat -and $cat[2]) { $list.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $cat[2]; FontSize = 12; Foreground = '#7C7C8E'; Margin = '2,0,0,10' })) | Out-Null }
    foreach ($row in [IO.File]::ReadAllLines($graphicsFile, [Text.Encoding]::UTF8)) {
        $f = $row -split '\|', 5; if ($f.Count -lt 5) { continue }
        if ((Get-GraphicsCategory $f[1]) -ne $script:graphicsTab) { continue }
        $sec, $key, $label, $choiceText, $about = $f
        if ($gpu.Amd -and $key -in $vodkaOnly) { continue }
        $opts = @('default') + @($choiceText -split ';' | Where-Object { $_ })
        $cur = $values["$sec|$key"]; if (-not $cur) { $cur = 'default' }
        if ($opts -notcontains $cur) { $opts += $cur }

        $card = New-Object Windows.Controls.Border -Property @{ Background = '#121218'; BorderBrush = '#2A2A36'; BorderThickness = 1; CornerRadius = 8; Padding = '14,10'; Margin = '0,0,0,6' }
        $g = New-Object Windows.Controls.Grid
        $c0 = New-Object Windows.Controls.ColumnDefinition; $c0.Width = '*'
        $c1 = New-Object Windows.Controls.ColumnDefinition; $c1.Width = 'Auto'
        $g.ColumnDefinitions.Add($c0); $g.ColumnDefinitions.Add($c1)
        $txt = New-Object Windows.Controls.StackPanel -Property @{ Margin = '0,0,14,0' }
        $nameRow = New-Object Windows.Controls.WrapPanel
        $nameRow.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $label; FontSize = 14; FontWeight = 'SemiBold'; Foreground = '#F2F2F5'; Margin = '0,0,8,0' })) | Out-Null
        if ($sec -eq 'untested') {
            $tag = New-Object Windows.Controls.Border -Property @{ BorderBrush = '#5A2440'; BorderThickness = 1; CornerRadius = 4; Padding = '5,0'; VerticalAlignment = 'Center'; ToolTip = 'O jogo lê esta opção, mas o efeito dela neste port não foi confirmado.' }
            $tag.Child = New-Object Windows.Controls.TextBlock -Property @{ Text = 'NÃO TESTADO'; FontSize = 9.5; FontWeight = 'Bold'; Foreground = '#A3A3B5' }
            $nameRow.Children.Add($tag) | Out-Null
        }
        $txt.Children.Add($nameRow) | Out-Null
        $txt.Children.Add((New-Object Windows.Controls.TextBlock -Property @{ Text = $about; FontSize = 12; Foreground = '#A3A3B5'; TextWrapping = 'Wrap'; Margin = '0,2,0,0' })) | Out-Null
        $g.Children.Add($txt) | Out-Null

        $pick = New-Object Windows.Controls.StackPanel -Property @{ Orientation = 'Horizontal'; VerticalAlignment = 'Center' }
        [Windows.Controls.Grid]::SetColumn($pick, 1)
        $prev = New-Object Windows.Controls.Button -Property @{ Content = '‹'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $val = New-Object Windows.Controls.TextBlock -Property @{ Width = 150; TextAlignment = 'Center'; VerticalAlignment = 'Center'; FontSize = 13; FontWeight = 'SemiBold' }
        $next = New-Object Windows.Controls.Button -Property @{ Content = '›'; Width = 34; FontSize = 16; Style = $win.FindResource('Btn'); Padding = '0' }
        $info = @{ Sec = $sec; Key = $key; Label = $label; Opts = $opts; Index = [array]::IndexOf($opts, $cur); Val = $val }
        $val.Text = Get-ValueName $cur
        $val.Foreground = $(if ($cur -eq 'default') { '#A3A3B5' } else { '#FF8CC2' })
        $prev.Tag = @($info, -1); $next.Tag = @($info, 1)
        foreach ($b in $prev, $next) { $b.Add_Click({ param($s, $e) Step-GraphicsValue $s.Tag[0] $s.Tag[1] }) }
        $pick.Children.Add($prev) | Out-Null; $pick.Children.Add($val) | Out-Null; $pick.Children.Add($next) | Out-Null
        $g.Children.Add($pick) | Out-Null
        $card.Child = $g
        $list.Children.Add($card) | Out-Null
    }
}

function Step-GraphicsValue($info, [int]$dir) {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de mudar os gráficos aqui (ou use o F10 dentro do jogo).'; return }
    $n = $info.Opts.Count
    $info.Index = ($info.Index + $dir + $n) % $n
    $v = $info.Opts[$info.Index]
    try {
        Set-IniKey $settingsIni $info.Sec $info.Key $v
        $info.Val.Text = Get-ValueName $v
        $info.Val.Foreground = $(if ($v -eq 'default') { '#A3A3B5' } else { '#FF8CC2' })
        $ui.Status.Text = "Salvo: $($info.Label) = $(Get-ValueName $v)"
    } catch { $ui.Status.Text = "Não deu para salvar: $($_.Exception.Message)" }
}

function Get-HagsState {
    # ETAPA 32: pergunta ao driver (D3DKMT, WDDM 2.7) se o Agendamento de GPU esta ligado de verdade.
    # So o registro (HwSchMode) dava falso "desligado" quando o valor nao existe (ligado por padrao no Windows 11).
    # 'on' | 'off' | 'reboot' (ligado nas configuracoes, falta reiniciar) | 'unknown'
    $reg = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers' -Name HwSchMode -ErrorAction SilentlyContinue).HwSchMode
    $live = $null
    try {
        if (-not ('StivenHags' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class StivenHags {
    [StructLayout(LayoutKind.Sequential)] struct ADAPTERINFO { public uint hAdapter; public uint LuidLow; public int LuidHigh; public uint NumOfSources; public int Precise; }
    [StructLayout(LayoutKind.Sequential)] struct ENUM2 { public uint NumAdapters; public IntPtr pAdapters; }
    [StructLayout(LayoutKind.Sequential)] struct QUERY { public uint hAdapter; public int Type; public IntPtr pData; public uint Size; }
    [StructLayout(LayoutKind.Sequential)] struct CLOSE { public uint hAdapter; }
    [DllImport("gdi32.dll")] static extern int D3DKMTEnumAdapters2(ref ENUM2 e);
    [DllImport("gdi32.dll")] static extern int D3DKMTQueryAdapterInfo(ref QUERY q);
    [DllImport("gdi32.dll")] static extern int D3DKMTCloseAdapter(ref CLOSE c);
    // -1: nenhum adaptador respondeu; 0: suportado e desligado; 1: ligado
    public static int Query() {
        ENUM2 e = new ENUM2();
        if (D3DKMTEnumAdapters2(ref e) != 0 || e.NumAdapters == 0) return -1;
        int sz = Marshal.SizeOf(typeof(ADAPTERINFO));
        e.pAdapters = Marshal.AllocHGlobal(sz * (int)e.NumAdapters);
        int result = -1;
        try {
            if (D3DKMTEnumAdapters2(ref e) != 0) return -1;
            IntPtr caps = Marshal.AllocHGlobal(4);
            try {
                for (int i = 0; i < e.NumAdapters; i++) {
                    ADAPTERINFO a = (ADAPTERINFO)Marshal.PtrToStructure(new IntPtr(e.pAdapters.ToInt64() + i * sz), typeof(ADAPTERINFO));
                    Marshal.WriteInt32(caps, 0);
                    QUERY q = new QUERY(); q.hAdapter = a.hAdapter; q.Type = 70; q.pData = caps; q.Size = 4;   // KMTQAITYPE_WDDM_2_7_CAPS
                    if (D3DKMTQueryAdapterInfo(ref q) == 0) {
                        int v = Marshal.ReadInt32(caps);
                        if ((v & 1) != 0) { if ((v & 2) != 0) result = 1; else if (result < 0) result = 0; }   // HwSchSupported, HwSchEnabled
                    }
                    CLOSE c = new CLOSE(); c.hAdapter = a.hAdapter; D3DKMTCloseAdapter(ref c);
                }
            } finally { Marshal.FreeHGlobal(caps); }
        } finally { Marshal.FreeHGlobal(e.pAdapters); }
        return result;
    }
}
'@
        }
        $live = [StivenHags]::Query()
    } catch { $live = $null }
    if ($env:STIVENLARP_LAUNCHER_FAKE_HAGS) { return $env:STIVENLARP_LAUNCHER_FAKE_HAGS }   # so para testar os avisos
    if ($live -eq 1) { return 'on' }
    if ($live -eq 0) { if ($reg -eq 2) { return 'reboot' } else { return 'off' } }
    # o driver nao respondeu: so o registro decide, e so 1 (desligado de proposito) conta como desligado
    if ($reg -eq 2) { return 'on' }
    if ($reg -eq 1) { return 'off' }
    return 'unknown'
}

$ui.BtnPlay.Add_Click({
    try {
        if (Test-GameOpen) { $ui.Status.Text = 'O jogo já está aberto.'; return }
        $core = if ($gpu.Amd) { 'larp-amd\larp.exe' } else { 'vodka.exe' }   # ETAPA 80
        if (-not (Test-Path (Join-Path $bin $core))) {
            # ETAPA 26: codigo-fonte do GitHub no lugar do pacote da Release
            $url = 'https://github.com/Stiven0101/StivenLVDK/releases/latest'
            $msg = "Falta o bin\$core`: esta pasta é o código-fonte do StivenLVDK, não o pacote para jogar.`n`nBaixe o StivenLVDK-vX.Y.zip em Assets, na página de Releases, e use a pasta dele.`n`nAbrir a página de download agora?"
            if ([Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNo', 'Warning') -eq 'Yes') { Start-Process $url }
            return
        }
        if (-not (Get-GameDir)) { Show-GameDir; return }
        if ($gpuUnsupported) {
            $msg = "Sua placa ($($gpu.Name)) não é suportada: o StivenLVDK é para NVIDIA RTX e, em teste, AMD, e o jogo deve fechar sozinho.`n`nTentar abrir assim mesmo?"
            if ([Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNo', 'Warning', 'No') -ne 'Yes') { return }
        }
        $mode = Get-Mode; $mult = Get-Mult
        # ETAPA 27: o DLSS Frame Generation (MFG Super Motion e o nativo) exige o Agendamento de GPU do Windows
        if ($mode -in 'dlss', 'native') {
            # ETAPA 32: estado real pelo driver; o registro sozinho dava falso "desligado"
            $hags = Get-HagsState
            if ($hags -eq 'off') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está desligado no Windows.`n`nSem ele a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nPara ligar: Configurações > Sistema > Vídeo > Gráficos, ative a opção e reinicie o PC.`n`nSim: abrir essas configurações agora.`nNão: jogar assim mesmo."
                if ([Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNo', 'Warning') -eq 'Yes') {
                    Start-Process 'ms-settings:display-advancedgraphics'
                    return
                }
            } elseif ($hags -eq 'reboot') {
                $msg = "O ""Agendamento de GPU acelerado por hardware"" está ligado nas configurações, mas o Windows só aplica depois de reiniciar o PC.`n`nAté reiniciar, a NVIDIA não liga o DLSS Frame Generation, e o MFG Super Motion não carrega.`n`nSim: jogar assim mesmo.`nNão: voltar (reinicie o PC e abra de novo)."
                if ([Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNo', 'Warning') -ne 'Yes') { return }
            }
        }
        $preset = if ($ui.PresetA.IsChecked) { 'A' } else { 'C' }
        $console = if ($ui.ConX.IsChecked) { 'X' } else { 'S' }

        $generator = if ($mode -eq 'native') { 'dlss' } else { $mode }
        Set-IniValue $settingsIni 'frame_generator' $generator ' = '
        Set-IniValue $settingsIni 'frame_generation' $mult ' = '
        if ($mode -eq 'dlss') { Set-IniValue $sm86Ini 'Preset' $preset '=' }
        $state.console = $console; $state.mode = $mode; $state.mult = $mult; $state.preset = $preset   # ETAPA 66: guarda junto o guide_seen
        $state | ConvertTo-Json | Set-Content $stateFile -Encoding utf8

        $args_ = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$(Join-Path $bin 'launch.ps1')`"")
        if ($console -eq 'S') { $args_ += '-SeriesS' }
        $args_ += switch ($mode) { 'dlss' { '-Sm86' } 'native' { '-NativeFg' } default { '-Mvfg' } }
        if ($gpu.Amd) { $args_ += '-Larp' }
        Start-Process powershell -ArgumentList $args_ -WorkingDirectory $here -WindowStyle Minimized
        $win.Close()
    } catch { $ui.Status.Text = "Erro: $($_.Exception.Message)" }
})

$ui.BtnRestore.Add_Click({
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de restaurar.'; return }
    $p = Join-Path $here 'padrao-stivenlarp'
    try {
        Copy-Item (Join-Path $p 'settings.ini') $settingsIni -Force
        Copy-Item (Join-Path $p 'launch.ps1') (Join-Path $bin 'launch.ps1') -Force
        Copy-Item (Join-Path $p 'vodka.exe') (Join-Path $bin 'vodka.exe') -Force
        Copy-Item (Join-Path $p 'options.ini') (Join-Path $here 'options.ini') -Force
        Copy-Item (Join-Path $p 'menu_style.ini') (Join-Path (Split-Path $settingsIni) 'menu_style.ini') -Force   # F10 com o menu novo (ETAPA 51)
        $ui.Status.Text = 'Padrão do StivenLVDK restaurado.'
    } catch { $ui.Status.Text = "Erro ao restaurar: $($_.Exception.Message)" }
})

$ui.BtnFolder.Add_Click({ Start-Process explorer.exe $here })

# --- ETAPA 70: saves. O jogo guarda em data\7952987A\saves\<usuario>\<perfil>\ (SARCnnnn = jogos salvos).
$saveRoot = Join-Path $here 'data\7952987A\saves'
function Get-SaveProfiles([string]$root) {
    # perfis = pastas que tem SARC* ou Player* dentro (o perfil do jogo, ex.: 00000000-...-00007952987a)
    if (-not (Test-Path $root)) { return @() }
    # a propria pasta conta: a confirmacao da importacao recebe o perfil direto (antes dizia "0 jogos salvos")
    @(@(Get-Item -LiteralPath $root -Force) + @(Get-ChildItem $root -Directory -Recurse -Depth 6 -ErrorAction SilentlyContinue) | Where-Object {
        @(Get-ChildItem $_.FullName -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'SARC*' -or $_.Name -like 'Player~*' }).Count -gt 0 })
}
function Get-SaveSummary([string]$root) {
    $p = @(Get-SaveProfiles $root)
    if ($p.Count -eq 0) { return @{ Count = 0; Last = $null } }
    $slots = @($p | ForEach-Object { Get-ChildItem $_.FullName -Directory -Filter 'SARC*' -ErrorAction SilentlyContinue })
    $last = $slots | ForEach-Object { Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue } | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    @{ Count = $slots.Count; Last = $(if ($last) { $last.LastWriteTime } else { $null }) }
}
function Show-Saves {
    $s = Get-SaveSummary $saveRoot
    $win.FindName('SaveText').Text = $(if ($s.Count -eq 0) { 'Nenhum jogo salvo ainda.' }
        else { '{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.' -f $s.Count, $s.Last })
}
function Find-SaveSource([string]$pick) {
    # aceita a pasta da outra instalacao, a data, a 7952987A, a saves ou o proprio perfil
    $cand = @(Get-SaveProfiles $pick)
    $mine = (Resolve-Path $saveRoot -ErrorAction SilentlyContinue).Path
    $cand = @($cand | Where-Object { -not ($mine -and $_.FullName.StartsWith($mine, [StringComparison]::OrdinalIgnoreCase)) } | Where-Object { $_.FullName -notmatch '\\saves-backup' })
    $cand | Sort-Object { (Get-ChildItem $_.FullName -Recurse -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1).LastWriteTime } -Descending | Select-Object -First 1
}
function Find-KnownSaves {
    # ETAPA 76: onde o Larp, o LarpCity e o VODKA guardam o save em %LOCALAPPDATA% (os mesmos lugares que o VODKA
    # procura): larp\data e as pastas dos launchers, ate dois niveis abaixo. Do mais novo para o mais antigo.
    $dirs = @(Join-Path $env:LOCALAPPDATA 'larp\data')
    foreach ($d in @(Get-ChildItem $env:LOCALAPPDATA -Directory -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'larp|americas|gta|vodka' })) {
        $dirs += Join-Path $d.FullName 'data'
        foreach ($s in @(Get-ChildItem $d.FullName -Directory -Force -ErrorAction SilentlyContinue)) {
            $dirs += Join-Path $s.FullName 'data'
            foreach ($q in @(Get-ChildItem $s.FullName -Directory -Force -ErrorAction SilentlyContinue)) { $dirs += Join-Path $q.FullName 'data' }
        }
    }
    $found = @()
    foreach ($d in @($dirs | Sort-Object -Unique)) {
        $saves = Join-Path $d '7952987A\saves'
        if (-not (Test-Path -LiteralPath $saves)) { continue }
        $p = Find-SaveSource $saves
        if (-not $p) { continue }
        $s = Get-SaveSummary $p.Parent.FullName
        if ($s.Count -gt 0) { $found += [pscustomobject]@{ Dir = $p; Count = $s.Count; Last = $s.Last } }
    }
    @($found | Sort-Object Last -Descending)
}
function Import-Save {
    if (Test-GameOpen) { $ui.Status.Text = 'Feche o jogo antes de importar o save.'; return }
    $src = $null
    $known = @(Find-KnownSaves)
    for ($i = 0; $i -lt $known.Count; $i++) {
        $k = $known[$i]
        $no = if ($i + 1 -lt $known.Count) { 'ver o próximo que achei' } else { 'escolher outra pasta' }
        $msg = "Achei um save do Larp/VODKA ({0} de {1}) em:`n{2}`n`n{3} jogo(s) salvo(s), o último em {4:dd/MM/yyyy HH:mm}.`n`nImportar este? (Não = {5})" -f ($i + 1), $known.Count, $k.Dir.FullName, $k.Count, $k.Last, $no
        $a = [Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNoCancel', 'Question')
        if ($a -eq 'Cancel') { return }
        if ($a -eq 'Yes') { $src = $k.Dir; break }
    }
    if (-not $src) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Escolha a pasta da outra instalação (StivenLVDK, StivenLarp, Larp ou VODKA) ou a pasta saves dela'
        $dlg.ShowNewFolderButton = $false
        if ($dlg.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
        $src = Find-SaveSource $dlg.SelectedPath
        if (-not $src) { [void][Windows.MessageBox]::Show("Não achei nenhum save em:`n$($dlg.SelectedPath)`n`nEscolha a pasta da outra instalação: a que tem data\7952987A\saves.", 'StivenLVDK', 'OK', 'Warning'); return }
    }
    $s = Get-SaveSummary $src.FullName
    $msg = "Importar o save de:`n$($src.FullName)`n`n{0} jogo(s) salvo(s), o último em {1:dd/MM/yyyy HH:mm}.`n`nO save atual será guardado em data\7952987A\saves-backup antes, e o importado entra no lugar dele." -f $s.Count, $s.Last
    if ([Windows.MessageBox]::Show($msg, 'StivenLVDK', 'YesNo', 'Question') -ne 'Yes') { return }
    try {
        $dest = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
        if ($dest) {
            $bk = Join-Path $here ('data\7952987A\saves-backup\' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'))
            New-Item -ItemType Directory -Force $bk | Out-Null
            Copy-Item $saveRoot $bk -Recurse -Force -ErrorAction Stop
            $destPath = $dest.FullName
            Remove-Item $destPath -Recurse -Force -ErrorAction Stop
        } else {
            # sem save ainda: usa o mesmo caminho relativo da origem (usuario\perfil)
            $destPath = Join-Path $saveRoot ((Split-Path (Split-Path $src.FullName -Parent) -Leaf) + '\' + $src.Name)
        }
        New-Item -ItemType Directory -Force $destPath | Out-Null
        Copy-Item (Join-Path $src.FullName '*') $destPath -Recurse -Force -ErrorAction Stop
        Show-Saves; $ui.Status.Text = 'Save importado. O anterior ficou em saves-backup.'
    } catch { [void][Windows.MessageBox]::Show("Não deu para importar: $($_.Exception.Message)`nO backup do save atual está em data\7952987A\saves-backup.", 'StivenLVDK', 'OK', 'Error') }
}
$win.FindName('BtnSaveOpen').Add_Click({
    New-Item -ItemType Directory -Force $saveRoot | Out-Null
    $p = @(Get-SaveProfiles $saveRoot) | Select-Object -First 1
    Start-Process explorer.exe $(if ($p) { $p.FullName } else { $saveRoot })
})
$win.FindName('BtnSaveImport').Add_Click({ Import-Save })
Show-Saves

# --- versao e aviso de versao nova (ETAPA 28) ---
$win.FindName('VerRun').Text = " v$appVersion"
function Test-Newer([string]$tag) { try { [version]($tag.Trim().TrimStart('v', 'V')) -gt [version]$appVersion } catch { $false } }
function Show-Update([string]$tag) {
    $ui.UpdateBox.Tag = "Nova versão $tag disponível!"

    $ui.UpdateBox.Visibility = 'Visible'
}
$ui.UpdateBox.Add_Click({ Start-Process $releasesUrl })
if ($env:STIVENLARP_LAUNCHER_FAKE_LATEST) {
    # so para teste: finge que esta e a ultima versao no GitHub
    if (Test-Newer $env:STIVENLARP_LAUNCHER_FAKE_LATEST) { Show-Update $env:STIVENLARP_LAUNCHER_FAKE_LATEST }
} elseif (-not $env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # pergunta ao GitHub a ultima Release sem travar a janela; sem internet, nao mostra nada
    $updPs = [powershell]::Create().AddScript({
        try {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            (Invoke-RestMethod 'https://api.github.com/repos/Stiven0101/StivenLVDK/releases/latest' `
                -Headers @{ 'User-Agent' = 'StivenLVDK-Launcher' } -TimeoutSec 8).tag_name
        } catch { $null }
    })
    $updAsync = $updPs.BeginInvoke()
    $updTimer = New-Object Windows.Threading.DispatcherTimer
    $updTimer.Interval = [TimeSpan]::FromMilliseconds(400)
    $updTimer.Add_Tick({
        if (-not $updAsync.IsCompleted) { return }
        $updTimer.Stop()
        try { $tag = @($updPs.EndInvoke($updAsync))[0]; if ($tag -and (Test-Newer "$tag")) { Show-Update "$tag" } } catch {}
        $updPs.Dispose()
    })
    $updTimer.Start()
}


if ($env:STIVENLARP_LAUNCHER_PAGE -eq 'graphics') { $win.FindName('NavGraphics').IsChecked = $true }   # so para conferir o visual
if ($env:STIVENLARP_LAUNCHER_SNAPSHOT) {
    # so para conferir o visual: desenha a janela num PNG e sai, sem abrir nada
    $win.Show(); $win.UpdateLayout()
    $rtb = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$win.ActualWidth), ([int]$win.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
    $rtb.Render($win)
    $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rtb))
    $fs = [IO.File]::Create($env:STIVENLARP_LAUNCHER_SNAPSHOT); $enc.Save($fs); $fs.Close()
    $win.Close(); return
}
$null = $win.ShowDialog()
